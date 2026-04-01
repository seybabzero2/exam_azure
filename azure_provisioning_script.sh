#!/bin/bash

# --- Configuration Variables ---
RESOURCE_GROUP_NAME="rg-leaderboard-exam-azure"
LOCATION="eastus" # Choose a region close to you
APP_SERVICE_PLAN_NAME="plan-leaderboard-exam-azure"
WEB_APP_NAME="webapp-leaderboard-exam-azure-$RANDOM" # Web app name must be globally unique
SQL_SERVER_NAME="sqlserver-leaderboard-exam-azure-$RANDOM" # SQL Server name must be globally unique
SQL_DATABASE_NAME="LeaderboardDB"
SQL_ADMIN_USERNAME="youradmin" # Replace with a strong username
SQL_ADMIN_PASSWORD="YourStrongPassword123!" # Replace with a strong password
APPINSIGHTS_NAME="appinsights-leaderboard-exam-azure"

echo "Starting Azure resource provisioning..."

# 1. Create Resource Group
echo "Creating resource group: $RESOURCE_GROUP_NAME in $LOCATION..."
az group create --name $RESOURCE_GROUP_NAME --location $LOCATION

# 2. Create Azure SQL Server and Database
echo "Creating SQL Server: $SQL_SERVER_NAME..."
az sql server create \
    --name $SQL_SERVER_NAME \
    --resource-group $RESOURCE_GROUP_NAME \
    --location $LOCATION \
    --admin-user $SQL_ADMIN_USERNAME \
    --admin-password $SQL_ADMIN_PASSWORD \
    --enable-public-network false # Disable public network access for security

echo "Configuring SQL Server firewall to allow Azure services..."
az sql server firewall-rule create \
    --resource-group $RESOURCE_GROUP_NAME \
    --server $SQL_SERVER_NAME \
    --name "AllowAzureServices" \
    --start-ip-address "0.0.0.0" \
    --end-ip-address "0.0.0.0"

echo "Creating SQL Database: $SQL_DATABASE_NAME on $SQL_SERVER_NAME..."
az sql db create \
    --resource-group $RESOURCE_GROUP_NAME \
    --server $SQL_SERVER_NAME \
    --name $SQL_DATABASE_NAME \
    --service-objective S0 # Basic tier, adjust as needed

# 3. Create App Service Plan
echo "Creating App Service Plan: $APP_SERVICE_PLAN_NAME (B1 tier)..."
az appservice plan create \
    --name $APP_SERVICE_PLAN_NAME \
    --resource-group $RESOURCE_GROUP_NAME \
    --location $LOCATION \
    --is-linux \
    --sku B1 # Basic tier, adjust as needed

# 4. Create Web App
echo "Creating Web App: $WEB_APP_NAME..."
az webapp create \
    --resource-group $RESOURCE_GROUP_NAME \
    --plan $APP_SERVICE_PLAN_NAME \
    --name $WEB_APP_NAME \
    --runtime "DOTNET|6.0" # Or "DOTNET|7.0" or "DOTNET|8.0" depending on your project's target framework

# 5. Create Application Insights
echo "Creating Application Insights: $APPINSIGHTS_NAME..."
az monitor app-insights component create \
    --app $APPINSIGHTS_NAME \
    --location $LOCATION \
    --resource-group $RESOURCE_GROUP_NAME \
    --kind web \
    --application-type web

# --- Configure Web App Settings ---
echo "Retrieving connection strings and instrumentation key..."

SQL_CONNECTION_STRING="Server=tcp:$SQL_SERVER_NAME.database.windows.net,1433;Initial Catalog=$SQL_DATABASE_NAME;Persist Security Info=False;User ID=$SQL_ADMIN_USERNAME;Password=$SQL_ADMIN_PASSWORD;MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
APPINSIGHTS_CONNECTION_STRING=$(az monitor app-insights component show --app $APPINSIGHTS_NAME --resource-group $RESOURCE_GROUP_NAME --query "connectionString" -o tsv)

echo "Updating Web App settings..."
az webapp config appsettings set \
    --name $WEB_APP_NAME \
    --resource-group $RESOURCE_GROUP_NAME \
    --settings \
        "ConnectionStrings:DefaultConnection=$SQL_CONNECTION_STRING" \
        "ApplicationInsights:ConnectionString=$APPINSIGHTS_CONNECTION_STRING" \
        "ASPNETCORE_ENVIRONMENT=Production"

echo "Provisioning complete!"
echo "Web App URL: https://$WEB_APP_NAME.azurewebsites.net"
echo "SQL Server Name: $SQL_SERVER_NAME"
echo "SQL Database Name: $SQL_DATABASE_NAME"
echo "Application Insights Name: $APPINSIGHTS_NAME"
echo "Remember to replace SQL_ADMIN_USERNAME and SQL_ADMIN_PASSWORD in the script with strong, secure values."
echo "Also, ensure your local machine's IP address is added to the SQL Server firewall if you need to connect directly (e.g., for migrations)."
echo "To deploy your application, use 'az webapp deployment user set' and 'az webapp deployment source config-local-git' or Azure DevOps/GitHub Actions."
