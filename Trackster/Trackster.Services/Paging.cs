using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public static class Paging
    {
        public static async Task<PagedResult<T>> ToPagedAsync<T>(this IQueryable<T> query, BaseSearchObject? search)
        {
            search ??= new BaseSearchObject();
            var count = await query.CountAsync();
            var items = await query.Skip(search.PageIndex() * search.PageSize()).Take(search.PageSize()).ToListAsync();
            return new PagedResult<T> { Count = count, ResultList = items };
        }

        // The same for a list already in memory, e.g. one combined from several tables
        public static PagedResult<T> ToPaged<T>(this IEnumerable<T> items, BaseSearchObject? search)
        {
            search ??= new BaseSearchObject();
            var all = items as IList<T> ?? items.ToList();
            return new PagedResult<T>
            {
                Count = all.Count,
                ResultList = all.Skip(search.PageIndex() * search.PageSize()).Take(search.PageSize()).ToList()
            };
        }
    }
}
