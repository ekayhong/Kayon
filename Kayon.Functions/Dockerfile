# Utilise l'image officielle .NET 10 SDK pour le build
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY . .
RUN dotnet restore "Kayon.Functions.Isolated.csproj"
RUN dotnet publish "Kayon.Functions.Isolated.csproj" -c Release -o /app/publish --self-contained -r linux-x64

# Utilise l'image officielle .NET 10 pour l'exécution Azure Functions Isolated
FROM mcr.microsoft.com/azure-functions/dotnet-isolated:4.28.0 AS base
WORKDIR /app
COPY --from=build /app/publish .
COPY local.settings.json .

ENV AzureWebJobsScriptRoot=/app \
    AzureFunctionsJobHost__Logging__Console__IsEnabled=true

ENTRYPOINT ["/app/Kayon.Functions.Isolated"]
