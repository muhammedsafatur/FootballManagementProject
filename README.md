# Football Management Project

An ASP.NET Core Web API prototype for modeling clubs, players, coaches, leagues, countries and club history. This is a backend foundation, not a working management game or a published API.

| Area | Current state |
| --- | --- |
| Domain and persistence | Entities, EF Core configurations, repositories and a SQL Server DbContext |
| Application layer | DTOs, mapping profiles, service implementations and an image-upload helper; not all services are wired into dependency injection |
| HTTP surface | Process liveness; no club/player CRUD controllers or committed database migrations yet |

## Run locally

Requires the .NET 8 SDK. From the repository root:

```sh
dotnet restore FootballManagement.sln
dotnet build FootballManagement.sln --no-restore
dotnet run --project "FootballManagement.WebApı/FootballManagement.WebApi.csproj" --launch-profile http
```

The folder name ends in the Turkish dotless `ı`. The development Swagger UI is at `http://localhost:5129/swagger`. The liveness check does not connect to SQL Server or Cloudinary and says nothing about database readiness:

```sh
curl --fail --silent --show-error http://localhost:5129/healthz
# Healthy
```

To check a clean startup and liveness on a loopback-only port, run `bash tools/smoke.sh` (.NET SDK and curl required).

For deliberate local integration work, use a disposable SQL Server instance and supply settings from a trusted local secret source. The smoke check does not read or write application data and needs no external service. Do not store environment-specific values in Git.

## Next milestones

1. Wire one vertical slice, starting with read-only club and player endpoints.
2. Add a reviewed migration and integration tests against a disposable database.
3. Add validation, authentication and documented image-upload policy before any deployment.
