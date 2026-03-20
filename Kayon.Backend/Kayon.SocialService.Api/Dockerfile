FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

COPY ["Kayon.SocialService.Api/Kayon.SocialService.Api.csproj", "Kayon.SocialService.Api/"]
RUN dotnet restore "Kayon.SocialService.Api/Kayon.SocialService.Api.csproj"

COPY . .
WORKDIR "/src/Kayon.SocialService.Api"
RUN dotnet publish -c Release -o /app/out

FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS runtime
WORKDIR /app
COPY --from=build /app/out .

EXPOSE 8080
ENTRYPOINT ["dotnet", "Kayon.SocialService.Api.dll"]
