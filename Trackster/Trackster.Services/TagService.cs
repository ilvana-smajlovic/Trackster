using System.Linq.Expressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Repository;

namespace Trackster.Services
{
    public interface ITagService : ICRUDService<Tags, Trackster.Model.SearchObjects.NameSearchObject, TagInsertRequest, TagUpdateRequest>, IReferenceDataService
    {
    }

    public class TagService : ReferenceDataService<Tags, TagInsertRequest, TagUpdateRequest>, ITagService
    {
        public TagService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected override string Label => "Tag";
        protected override Expression<Func<Tags, int>> IdOf => t => t.tag_id;
        protected override Expression<Func<Tags, string>> NameOf => t => t.name;
        protected override int MaxNameLength => MediaService.MaxTagLength;

        // Same as tags typed on a title's form
        protected override string NormalizeName(string name) => MediaService.NormalizeTag(name);

        protected override IQueryable<int> UsageIds() => Context.MediaTags.Select(t => t.tag_id);

        // A tag is only a label, so deleting it just takes it off its titles
        public override async Task<Tags> Delete(int id)
        {
            var tag = await Find(id);
            Context.MediaTags.RemoveRange(await Context.MediaTags.Where(t => t.tag_id == id).ToListAsync());
            Context.Tags.Remove(tag);
            await Context.SaveChangesAsync();
            return tag;
        }
    }
}
