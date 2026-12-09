using System.Linq.Expressions;
using System.Reflection;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    // Lists the admin manages but users only pick from
    public interface IReferenceDataService
    {
        // How many titles (or cast and crew links) use each entry, by id
        Task<Dictionary<int, int>> GetUsage();
    }

    public abstract class ReferenceDataService<TModel, TInsert, TUpdate>
        : BaseCRUDService<TModel, NameSearchObject, TInsert, TUpdate>, IReferenceDataService
        where TModel : class
    {
        protected ReferenceDataService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected abstract string Label { get; }
        protected abstract Expression<Func<TModel, int>> IdOf { get; }
        protected abstract Expression<Func<TModel, string>> NameOf { get; }
        protected virtual int MaxNameLength => 50;

        protected abstract IQueryable<int> UsageIds();

        // What uses an entry, for the "can't delete" message, e.g. "title"
        protected virtual string UsedBy => "title";

        protected virtual string NormalizeName(string name) => name.Trim();

        protected virtual void Validate(TModel entity) { }

        public override IQueryable<TModel> AddFilter(NameSearchObject search, IQueryable<TModel> query)
        {
            var term = search?.name?.Trim();
            if (!string.IsNullOrEmpty(term))
            {
                var nameOf = NameOf;
                // name.Contains(term), which SQL Server compares ignoring case
                var contains = Expression.Call(nameOf.Body,
                    typeof(string).GetMethod(nameof(string.Contains), new[] { typeof(string) })!,
                    Expression.Constant(term));
                query = query.Where(Expression.Lambda<Func<TModel, bool>>(contains, nameOf.Parameters));
            }
            return query.OrderBy(NameOf);
        }

        public Task<Dictionary<int, int>> GetUsage()
        {
            return UsageIds()
                .GroupBy(id => id)
                .Select(g => new { id = g.Key, count = g.Count() })
                .ToDictionaryAsync(g => g.id, g => g.count);
        }

        public override async Task<TModel> Insert(TInsert request)
        {
            var entity = Mapper.Map<TModel>(request);
            await Check(entity, 0);
            Context.Add(entity);
            await Context.SaveChangesAsync();
            return entity;
        }

        public override async Task<TModel> Update(int id, TUpdate request)
        {
            var entity = await Find(id);
            Mapper.Map(request, entity);
            // The request may carry its own id; the one in the address wins
            IdProperty.SetValue(entity, id);
            await Check(entity, id);
            await Context.SaveChangesAsync();
            return entity;
        }

        public override async Task<TModel> Delete(int id)
        {
            var entity = await Find(id);
            var uses = await UsageIds().CountAsync(usedId => usedId == id);
            if (uses > 0)
            {
                throw new UserException(
                    $"{Label} \"{NameProperty.GetValue(entity)}\" is used by {uses} {Plural(UsedBy, uses)}. " +
                    $"Change {(uses == 1 ? "it" : "them")} first.");
            }
            Context.Remove(entity);
            await Context.SaveChangesAsync();
            return entity;
        }

        protected async Task<TModel> Find(int id)
        {
            return await Context.Set<TModel>().FindAsync(id)
                ?? throw new UserException($"{Label} not found. It may have been deleted.");
        }

        protected static string Plural(string word, int count) => count == 1 ? word : word + "s";

        private PropertyInfo IdProperty => (PropertyInfo)((MemberExpression)IdOf.Body).Member;
        private PropertyInfo NameProperty => (PropertyInfo)((MemberExpression)NameOf.Body).Member;

        private async Task Check(TModel entity, int id)
        {
            var name = NormalizeName(NameProperty.GetValue(entity) as string ?? "");
            if (name.Length == 0)
            {
                throw new UserException($"{Label} name is required");
            }
            if (name.Length > MaxNameLength)
            {
                throw new UserException($"{Label} name can be at most {MaxNameLength} characters");
            }
            NameProperty.SetValue(entity, name);

            // Each read of NameOf or IdOf builds a new tree, with its own parameter, so each is read once
            var nameOf = NameOf;
            var idOf = IdOf;
            // Another entry with the same name (ignoring case, as SQL Server does)
            var sameName = Expression.Lambda<Func<TModel, bool>>(
                Expression.AndAlso(
                    Expression.Equal(nameOf.Body, Expression.Constant(name)),
                    Expression.NotEqual(
                        new ParameterSwap(idOf.Parameters[0], nameOf.Parameters[0]).Visit(idOf.Body),
                        Expression.Constant(id))),
                nameOf.Parameters);
            if (await Context.Set<TModel>().AnyAsync(sameName))
            {
                throw new UserException($"{Label} \"{name}\" already exists");
            }

            Validate(entity);
        }

        // Uses one lambda's body with another's parameter, so the two combine into a query EF can translate
        private class ParameterSwap : ExpressionVisitor
        {
            private readonly ParameterExpression _from, _to;

            public ParameterSwap(ParameterExpression from, ParameterExpression to)
            {
                _from = from;
                _to = to;
            }

            protected override Expression VisitParameter(ParameterExpression node) =>
                node == _from ? _to : node;
        }
    }
}
