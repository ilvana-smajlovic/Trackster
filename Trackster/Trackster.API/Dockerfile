# The main service: the REST API for the desktop and mobile apps.
# Built from the Trackster/ folder (see docker-compose.yml).

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
# Project files first, so the restore layer is reused until a dependency changes
COPY ["Trackster.API/Trackster.API.csproj", "Trackster.API/"]
COPY ["Trackster.Services/Trackster.Services.csproj", "Trackster.Services/"]
COPY ["Trackster.Repository/Trackster.Repository.csproj", "Trackster.Repository/"]
COPY ["Trackster.Model/Trackster.Model.csproj", "Trackster.Model/"]
RUN dotnet restore "Trackster.API/Trackster.API.csproj"
COPY . .
RUN dotnet publish "Trackster.API/Trackster.API.csproj" -c Release -o /app/publish --no-restore /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app
COPY --from=build /app/publish .
# Folders the API writes to. docker-compose.yml mounts volumes on them, which
# take this ownership, so the non-root "app" user can write there.
RUN mkdir -p logs media_images profile_pictures && chown -R app:app logs media_images profile_pictures
USER app
EXPOSE 8080
ENTRYPOINT ["dotnet", "Trackster.API.dll"]
