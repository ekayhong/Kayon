FROM mcr.microsoft.com/dotnet/aspnet:10.0-preview AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:10.0-preview AS build
WORKDIR /src
# Surcharger global.json pour éviter la contrainte de version exacte
RUN echo '{"sdk":{"rollForward":"latestMajor"}}' > /src/global.json
COPY ["src/Kayon.BackOffice.Web/Kayon.BackOffice.Web.csproj", "src/Kayon.BackOffice.Web/"]
COPY ["src/Kayon.BackOffice.Application/Kayon.BackOffice.Application.csproj", "src/Kayon.BackOffice.Application/"]
COPY ["src/Kayon.BackOffice.Infrastructure/Kayon.BackOffice.Infrastructure.csproj", "src/Kayon.BackOffice.Infrastructure/"]
RUN dotnet restore "src/Kayon.BackOffice.Web/Kayon.BackOffice.Web.csproj"
COPY . .
# Écraser le global.json copié par COPY
RUN echo '{"sdk":{"rollForward":"latestMajor"}}' > /src/global.json
RUN dotnet publish "src/Kayon.BackOffice.Web/Kayon.BackOffice.Web.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=build /app/publish .
ENV ASPNETCORE_ENVIRONMENT=Production
ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_FORWARDEDHEADERS_ENABLED=true
ENTRYPOINT ["dotnet", "Kayon.BackOffice.Web.dll"]
