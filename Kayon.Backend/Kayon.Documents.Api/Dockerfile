FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build-runner


WORKDIR /src

# Copy only the project file first
COPY ["Kayon.Documents.Api/Kayon.Documents.Api.csproj", "Kayon.Documents.Api/"]

# Restore NuGet packages
RUN dotnet restore "Kayon.Documents.Api/Kayon.Documents.Api.csproj"

# Copy all source files
COPY . .

# Navigate to project directory and build
WORKDIR "/src/Kayon.Documents.Api"

# Build the project
RUN dotnet build -c Release --no-restore

# Publish the project
RUN dotnet publish -c Release --no-build -o /app/out

# Install Playwright Chromium into a shared location
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
RUN dotnet tool install --global Microsoft.Playwright.CLI \
    && /root/.dotnet/tools/playwright install chromium


FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS runtime

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    libnss3 \
    libnspr4 \
    libatk-bridge2.0-0 \
    libatk1.0-0 \
    libcups2 \
    libdrm2 \
    libx11-6 \
    libxcomposite1 \
    libxdamage1 \
    libxfixes3 \
    libxrandr2 \
    libgbm1 \
    libxkbcommon0 \
    libasound2 \
    libpangocairo-1.0-0 \
    libpango-1.0-0 \
    libgtk-3-0 \
    fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy published app from build stage
COPY --from=build-runner /app/out .

# Copy Playwright browsers from build stage
COPY --from=build-runner /ms-playwright /ms-playwright

# Use Playwright browser cache location
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

# Create directories
RUN mkdir -p /tmp/kayon-documents /app/documents && \
    chmod 755 /tmp/kayon-documents /app/documents

# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Run the application
ENTRYPOINT ["dotnet", "Kayon.Documents.Api.dll"]
