using MapsterMapper;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services.MediaStateMachine
{
    public class InitialMediaState : BaseMediaState
    {
        public InitialMediaState(TracksterContext context, IMapper mapper, IServiceProvider serviceProvider) : base(context, mapper, serviceProvider)
        {
        }

        public override List<string> AllowedActions(Media? entity) => new() { ActionInsert };
    }
}
