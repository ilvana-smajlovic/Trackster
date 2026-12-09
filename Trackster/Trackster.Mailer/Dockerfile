# The auxiliary service: takes the emails the API puts on RabbitMQ and sends
# them over SMTP, in its own container and process.
# Built from the Trackster/ folder (see docker-compose.yml).

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
# Project files first, so the restore layer is reused until a dependency changes
COPY ["Trackster.Mailer/Trackster.Mailer.csproj", "Trackster.Mailer/"]
COPY ["Trackster.Model/Trackster.Model.csproj", "Trackster.Model/"]
RUN dotnet restore "Trackster.Mailer/Trackster.Mailer.csproj"
COPY Trackster.Mailer/ Trackster.Mailer/
COPY Trackster.Model/ Trackster.Model/
# The shared file logger and settings loader (linked from the API project)
COPY Trackster.API/Logging/FileLoggerProvider.cs Trackster.API/Logging/
COPY Trackster.API/Configuration/EnvSettings.cs Trackster.API/Configuration/
RUN dotnet publish "Trackster.Mailer/Trackster.Mailer.csproj" -c Release -o /app/publish --no-restore /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/runtime:8.0 AS final
WORKDIR /app
COPY --from=build /app/publish .
RUN mkdir -p logs && chown app:app logs
USER app
ENTRYPOINT ["dotnet", "Trackster.Mailer.dll"]
