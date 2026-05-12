FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src
COPY ["Kayon.Billing.Api/Kayon.Billing.Api.csproj", "Kayon.Billing.Api/"]
RUN dotnet restore "Kayon.Billing.Api/Kayon.Billing.Api.csproj"
COPY . .
WORKDIR "/src/Kayon.Billing.Api"
RUN dotnet publish "Kayon.Billing.Api.csproj" -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "Kayon.Billing.Api.dll"]
