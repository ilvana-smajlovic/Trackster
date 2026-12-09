using MapsterMapper;
using Microsoft.Extensions.DependencyInjection;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services.MediaStateMachine
{
    public class BaseMediaState
    {
        // An action the title's current state doesn't allow (see AllowedActions)
        protected const string NotAllowedHere = "That can't be done to a title in its current state";

        public const string ActionInsert = "Insert";
        public const string ActionUpdate = "Update";
        public const string ActionActivate = "Activate";
        public const string ActionHide = "Hide";
        public const string ActionEdit = "Edit";

        public TracksterContext Context { get; set; }
        public IMapper Mapper { get; set; }
        public IServiceProvider ServiceProvider { get; set; }

        public BaseMediaState(TracksterContext context, IMapper mapper, IServiceProvider serviceProvider)
        {
            Context = context;
            Mapper = mapper;
            ServiceProvider = serviceProvider;
        }

        public virtual Task<Media> Activate(int id) => throw new UserException(NotAllowedHere);

        public virtual Task<Media> Hide(int id) => throw new UserException(NotAllowedHere);

        public virtual Task<Media> Edit(int id) => throw new UserException(NotAllowedHere);

        public virtual List<string> AllowedActions(Media? entity) => throw new UserException(NotAllowedHere);

        protected async Task<Media> MoveTo(int id, string state)
        {
            var entity = await Context.Media.FindAsync(id) ?? throw new NotFoundException("Title not found");
            entity.state_machine = state;
            await Context.SaveChangesAsync();
            return entity;
        }

        public BaseMediaState CreateState(string stateName)
        {
            return stateName switch
            {
                MediaStates.Initial => ServiceProvider.GetRequiredService<InitialMediaState>(),
                MediaStates.Draft => ServiceProvider.GetRequiredService<DraftMediaState>(),
                MediaStates.Active => ServiceProvider.GetRequiredService<ActiveMediaState>(),
                MediaStates.Hidden => ServiceProvider.GetRequiredService<HiddenMediaState>(),
                _ => throw new InvalidOperationException($"Unknown title state \"{stateName}\"")
            };
        }
    }
}
