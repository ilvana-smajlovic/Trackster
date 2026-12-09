using MapsterMapper;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services.MediaStateMachine
{
    public class ActiveMediaState : BaseMediaState
    {
        public ActiveMediaState(TracksterContext context, IMapper mapper, IServiceProvider serviceProvider) : base(context, mapper, serviceProvider)
        {
        }

        public override Task<Media> Hide(int id) => MoveTo(id, MediaStates.Hidden);

        public override List<string> AllowedActions(Media? entity) => new() { ActionHide };
    }
}
