# Use the official .NET 8 SDK image to build the app
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy csproj files and restore dependencies
COPY ["Tienda.API/Tienda.API.csproj", "Tienda.API/"]
COPY ["Tienda.Modelos/Tienda.Modelos.csproj", "Tienda.Modelos/"]
RUN dotnet restore "Tienda.API/Tienda.API.csproj"

# Copy everything else and build
COPY . .
WORKDIR "/src/Tienda.API"
RUN dotnet build "Tienda.API.csproj" -c Release -o /app/build

# Publish the app
FROM build AS publish
RUN dotnet publish "Tienda.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Use the official ASP.NET Core runtime image
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "Tienda.API.dll"]