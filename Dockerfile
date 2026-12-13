# ---- Build stage: full .NET SDK ----
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY global.json ./
COPY src/ClinicalSummary.Api/ClinicalSummary.Api.csproj src/ClinicalSummary.Api/
RUN dotnet restore src/ClinicalSummary.Api/ClinicalSummary.Api.csproj
COPY . .
RUN dotnet publish src/ClinicalSummary.Api/ClinicalSummary.Api.csproj -c Release -o /app/publish /p:UseAppHost=false

# ---- Runtime stage: small image, runtime only ----
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=build /app/publish .
USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "ClinicalSummary.Api.dll"]
