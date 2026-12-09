using MapsterMapper;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services.MediaStateMachine
{
    public class HiddenMediaState : BaseMediaState
    {
        public HiddenMediaState(TracksterContext context, IMapper mapper, IServiceProvider serviceProvider) : base(context, mapper, serviceProvider)
        {
        }

        public override Task<Media> Edit(int id) => MoveTo(id, MediaStates.Draft);

        public override List<string> AllowedActions(Media? entity) => new() { ActionEdit };
    }
}
