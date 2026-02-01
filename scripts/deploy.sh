#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default values
ENVIRONMENT="${ENVIRONMENT:-dev}"
ACTION="${1:-plan}"

usage() {
    echo "Usage: $0 [plan|apply|destroy] [environment]"
    echo ""
    echo "Actions:"
    echo "  plan    - Run terraform plan (default)"
    echo "  apply   - Run terraform apply"
    echo "  destroy - Run terraform destroy"
    echo ""
    echo "Environment:"
    echo "  Set ENVIRONMENT variable or pass as second argument (default: dev)"
    echo ""
    echo "Examples:"
    echo "  $0 plan dev"
    echo "  $0 apply prod"
    echo "  ENVIRONMENT=prod $0 apply"
    exit 1
}

check_prerequisites() {
    echo "🔍 Checking prerequisites..."

    # Check if Terraform is installed
    if ! command -v terraform &> /dev/null; then
        echo -e "${RED}❌ Terraform is not installed${NC}"
        exit 1
    fi

    # Check if AWS CLI is installed
    if ! command -v aws &> /dev/null; then
        echo -e "${RED}❌ AWS CLI is not installed${NC}"
        exit 1
    fi

    # Check AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        echo -e "${RED}❌ AWS credentials not configured${NC}"
        echo "   Run: aws configure"
        exit 1
    fi

    echo -e "${GREEN}✅ Prerequisites check passed${NC}"
}

validate_environment() {
    local env_file="${TERRAFORM_DIR}/environments/${ENVIRONMENT}/terraform.tfvars"
    
    if [ ! -f "${env_file}" ]; then
        echo -e "${RED}❌ Environment file not found: ${env_file}${NC}"
        exit 1
    fi

    echo -e "${GREEN}✅ Using environment: ${ENVIRONMENT}${NC}"
}

run_terraform() {
    cd "${TERRAFORM_DIR}"

    # Initialize Terraform if needed
    if [ ! -d ".terraform" ]; then
        echo "🔧 Initializing Terraform..."
        terraform init
    fi

    # Copy environment-specific tfvars
    if [ -f "environments/${ENVIRONMENT}/terraform.tfvars" ]; then
        cp "environments/${ENVIRONMENT}/terraform.tfvars" terraform.tfvars
        echo "📋 Using variables from environments/${ENVIRONMENT}/terraform.tfvars"
    fi

    case "${ACTION}" in
        plan)
            echo "📋 Running Terraform plan..."
            terraform plan -out=tfplan
            echo ""
            echo -e "${GREEN}✅ Plan completed successfully${NC}"
            echo "   Review the plan above, then run: $0 apply ${ENVIRONMENT}"
            ;;
        apply)
            echo "🚀 Applying Terraform configuration..."
            
            # Use saved plan if exists, otherwise create new plan
            if [ -f "tfplan" ]; then
                terraform apply tfplan
            else
                terraform apply -auto-approve
            fi
            
            echo ""
            echo -e "${GREEN}✅ Infrastructure deployed successfully!${NC}"
            echo ""
            echo "📊 Outputs:"
            terraform output
            echo ""
            echo "📦 Next step: Deploy WordPress application"
            echo "   Run: ./scripts/create-source-bundle.sh"
            ;;
        destroy)
            echo -e "${YELLOW}⚠️  WARNING: This will destroy all infrastructure!${NC}"
            read -p "Are you sure? Type 'yes' to continue: " confirm
            if [ "${confirm}" != "yes" ]; then
                echo "Cancelled."
                exit 0
            fi
            terraform destroy -auto-approve
            echo -e "${GREEN}✅ Infrastructure destroyed${NC}"
            ;;
        *)
            echo -e "${RED}❌ Unknown action: ${ACTION}${NC}"
            usage
            ;;
    esac
}

# Main execution
if [ "${ACTION}" = "-h" ] || [ "${ACTION}" = "--help" ]; then
    usage
fi

# Override environment if provided as second argument
if [ -n "${2:-}" ]; then
    ENVIRONMENT="${2}"
fi

check_prerequisites
validate_environment
run_terraform
