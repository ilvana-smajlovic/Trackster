using MapsterMapper;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services.MediaStateMachine
{
    // A title an admin is still preparing; users don't see it yet
    public class DraftMediaState : BaseMediaState
    {
        public DraftMediaState(TracksterContext context, IMapper mapper, IServiceProvider serviceProvider) : base(context, mapper, serviceProvider)
        {
        }

        public override Task<Media> Activate(int id) => MoveTo(id, MediaStates.Active);

        public override Task<Media> Hide(int id) => MoveTo(id, MediaStates.Hidden);

        public override List<string> AllowedActions(Media? entity) => new() { ActionActivate, ActionUpdate, ActionHide };
    }
}