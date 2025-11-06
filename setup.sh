#!/bin/bash

# Kubernetes Project Setup Script
# This script helps you get started with the k8s-project-plus exercises

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if kubectl is installed
check_kubectl() {
    if ! command -v kubectl &> /dev/null; then
        print_error "kubectl is not installed. Please install kubectl first."
        exit 1
    fi
    print_success "kubectl is installed"
}

# Check if cluster is accessible
check_cluster() {
    if ! kubectl cluster-info &> /dev/null; then
        print_error "Cannot connect to Kubernetes cluster. Please check your kubeconfig."
        exit 1
    fi
    print_success "Connected to Kubernetes cluster"
    kubectl cluster-info
}

# Setup namespace for exercises
setup_namespace() {
    print_status "Setting up namespace for exercises..."
    kubectl create namespace k8s-exercises --dry-run=client -o yaml | kubectl apply -f -
    print_success "Namespace 'k8s-exercises' is ready"
}

# Function to run specific exercise
run_exercise() {
    local exercise_num=$1
    local exercise_name=$2
    
    print_status "Running Exercise $exercise_num: $exercise_name"
    
    case $exercise_num in
        1)
            print_status "Deploying basic web application..."
            kubectl apply -f 01-basic-setup/
            print_success "Basic setup deployed. Check with: kubectl get pods,svc"
            ;;
        2)
            print_status "Setting up ConfigMaps and Secrets..."
            kubectl apply -f 02-config-secrets/
            print_success "Config and secrets deployed. Check with: kubectl get configmaps,secrets"
            ;;
        3)
            print_status "Deploying networking examples..."
            kubectl apply -f 03-networking/
            print_success "Networking examples deployed. Check with: kubectl get svc,ingress"
            ;;
        4)
            print_status "Setting up storage examples..."
            kubectl apply -f 04-storage/
            print_success "Storage examples deployed. Check with: kubectl get pv,pvc"
            ;;
        5)
            print_status "Deploying scaling examples..."
            kubectl apply -f 05-scaling/
            print_success "Scaling examples deployed. Check with: kubectl get hpa,pdb"
            ;;
        6)
            print_status "Setting up monitoring..."
            kubectl apply -f 06-monitoring/
            print_success "Monitoring deployed. Check with: kubectl get pods -n kube-system"
            ;;
        7)
            print_status "Deploying CI/CD examples..."
            kubectl apply -f 07-cicd/
            print_success "CI/CD examples deployed. Check with: kubectl get deployments"
            ;;
        8)
            print_status "Applying security configurations..."
            kubectl apply -f 08-security/
            print_success "Security configs applied. Check with: kubectl get serviceaccounts,roles"
            ;;
        9)
            print_status "Setting up advanced features..."
            kubectl apply -f 09-advanced/
            print_success "Advanced features deployed."
            ;;
        *)
            print_error "Invalid exercise number: $exercise_num"
            ;;
    esac
}

# Cleanup function
cleanup() {
    print_warning "This will delete all resources created by the exercises."
    read -p "Are you sure? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_status "Cleaning up resources..."
        
        # Delete in reverse order to handle dependencies
        kubectl delete -f 09-advanced/ --ignore-not-found=true
        kubectl delete -f 08-security/ --ignore-not-found=true
        kubectl delete -f 07-cicd/ --ignore-not-found=true
        kubectl delete -f 06-monitoring/ --ignore-not-found=true
        kubectl delete -f 05-scaling/ --ignore-not-found=true
        kubectl delete -f 04-storage/ --ignore-not-found=true
        kubectl delete -f 03-networking/ --ignore-not-found=true
        kubectl delete -f 02-config-secrets/ --ignore-not-found=true
        kubectl delete -f 01-basic-setup/ --ignore-not-found=true
        
        # Delete namespaces
        kubectl delete namespace k8s-exercises --ignore-not-found=true
        kubectl delete namespace test-namespace --ignore-not-found=true
        kubectl delete namespace frontend --ignore-not-found=true
        kubectl delete namespace backend --ignore-not-found=true
        kubectl delete namespace database --ignore-not-found=true
        kubectl delete namespace production --ignore-not-found=true
        
        print_success "Cleanup completed"
    else
        print_status "Cleanup cancelled"
    fi
}

# Show help
show_help() {
    echo "Kubernetes Project Setup Script"
    echo
    echo "Usage: $0 [OPTION]"
    echo
    echo "Options:"
    echo "  check     - Check prerequisites (kubectl, cluster connectivity)"
    echo "  setup     - Setup initial namespace and prerequisites"
    echo "  run <n>   - Run specific exercise (1-9)"
    echo "  all       - Run all exercises"
    echo "  cleanup   - Remove all created resources"
    echo "  help      - Show this help message"
    echo
    echo "Exercise List:"
    echo "  1 - Basic Setup & Verification"
    echo "  2 - Configuration & Secrets"
    echo "  3 - Networking & Services"
    echo "  4 - Storage & Persistence"
    echo "  5 - Scaling & Availability"
    echo "  6 - Monitoring & Logging"
    echo "  7 - CI/CD & Image Management"
    echo "  8 - Security"
    echo "  9 - Advanced & Troubleshooting"
}

# Main script logic
main() {
    case ${1:-help} in
        check)
            print_status "Checking prerequisites..."
            check_kubectl
            check_cluster
            print_success "All prerequisites met!"
            ;;
        setup)
            check_kubectl
            check_cluster
            setup_namespace
            print_success "Setup completed. You can now run exercises with: $0 run <number>"
            ;;
        run)
            if [ -z "$2" ]; then
                print_error "Please specify exercise number (1-9)"
                exit 1
            fi
            check_kubectl
            check_cluster
            
            case $2 in
                1) run_exercise 1 "Basic Setup & Verification" ;;
                2) run_exercise 2 "Configuration & Secrets" ;;
                3) run_exercise 3 "Networking & Services" ;;
                4) run_exercise 4 "Storage & Persistence" ;;
                5) run_exercise 5 "Scaling & Availability" ;;
                6) run_exercise 6 "Monitoring & Logging" ;;
                7) run_exercise 7 "CI/CD & Image Management" ;;
                8) run_exercise 8 "Security" ;;
                9) run_exercise 9 "Advanced & Troubleshooting" ;;
                *) print_error "Invalid exercise number. Use 1-9." ;;
            esac
            ;;
        all)
            check_kubectl
            check_cluster
            setup_namespace
            for i in {1..9}; do
                run_exercise $i "Exercise $i"
                sleep 2
            done
            print_success "All exercises deployed!"
            ;;
        cleanup)
            cleanup
            ;;
        help|*)
            show_help
            ;;
    esac
}

# Run main function
main "$@"