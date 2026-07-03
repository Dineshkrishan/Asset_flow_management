# AssetFlow Ecosystem ECR Deployer Script
# Automates Docker ECR login, building, tagging, and pushing of the 8 services.

$AWS_CLI = "C:\Program Files\Amazon\AWSCLIV2\aws.exe"
$AWS_ACCOUNT_ID = "968077439955"
$AWS_REGION = "us-east-1"
$ECR_REGISTRY = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

# Define the 8 services with their local context paths and target repo names
$SERVICES = @(
    @{ Name = "bank-backend"; Path = "bank-simulator/backend" },
    @{ Name = "bank-frontend"; Path = "bank-simulator/frontend" },
    @{ Name = "assetflow-backend"; Path = "assetflow-system/backend" },
    @{ Name = "assetflow-frontend"; Path = "assetflow-system/frontend" },
    @{ Name = "consumer-service"; Path = "assetflow-system/consumer-service" },
    @{ Name = "ml-service"; Path = "assetflow-system/ml-service" },
    @{ Name = "ai-service"; Path = "assetflow-system/ai-service" },
    @{ Name = "tax-service"; Path = "assetflow-system/tax-service" }
)

Write-Host "Authenticating Docker to ECR at $ECR_REGISTRY..."
$loginPass = & $AWS_CLI ecr get-login-password --region $AWS_REGION
$loginPass | docker login --username AWS --password-stdin $ECR_REGISTRY

if ($LASTEXITCODE -ne 0) {
    Write-Error "ECR Authentication failed. Please check your AWS credentials."
    exit 1
}

Write-Host "Docker successfully authenticated with ECR."

foreach ($svc in $SERVICES) {
    $name = $svc.Name
    $path = $svc.Path
    $tag = "${ECR_REGISTRY}/${name}:latest"
    
    Write-Host "Building service $name from $path..."
    docker build -t $name $path
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed to build Docker image for $name"
        exit 1
    }
    
    Write-Host "Tagging image as $tag..."
    docker tag "${name}:latest" $tag
    
    Write-Host "Pushing image to ECR..."
    docker push $tag
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed to push $name to ECR"
        exit 1
    }
    
    Write-Host "Service $name deployed to ECR!"
}

Write-Host "All services successfully built, tagged, and pushed to Amazon ECR!"
