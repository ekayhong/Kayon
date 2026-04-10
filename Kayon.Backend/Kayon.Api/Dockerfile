# Dockerfile pour l'API Kayon .NET
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src
COPY ["Kayon.Api/Kayon.Api.csproj", "Kayon.Api/"]
RUN dotnet restore "Kayon.Api/Kayon.Api.csproj"
COPY . .
WORKDIR "/src/Kayon.Api"
RUN dotnet build "Kayon.Api.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "Kayon.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENV ASPNETCORE_ENVIRONMENT=Development
ENV ASPNETCORE_URLS=http://+:8080
ENTRYPOINT ["dotnet", "Kayon.Api.dll"]