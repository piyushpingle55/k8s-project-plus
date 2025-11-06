# Useful kubectl aliases and functions for the exercises

# Basic aliases
alias k='kubectl'
alias kg='kubectl get'
alias kd='kubectl describe'
alias kdel='kubectl delete'
alias ka='kubectl apply'
alias kex='kubectl exec -it'
alias klog='kubectl logs'

# Pod operations
alias kgp='kubectl get pods'
alias kgpw='kubectl get pods -o wide'
alias kgpa='kubectl get pods --all-namespaces'
alias kdp='kubectl describe pod'
alias kdelp='kubectl delete pod'

# Service operations
alias kgs='kubectl get svc'
alias kds='kubectl describe svc'
alias kdels='kubectl delete svc'

# Deployment operations
alias kgd='kubectl get deployments'
alias kdd='kubectl describe deployment'
alias kdeld='kubectl delete deployment'

# ConfigMap and Secret operations
alias kgcm='kubectl get configmaps'
alias kgs='kubectl get secrets'
alias kdcm='kubectl describe configmap'
alias kdss='kubectl describe secret'

# Namespace operations
alias kgns='kubectl get namespaces'
alias kcn='kubectl config set-context --current --namespace'

# Logs and debugging
alias klogf='kubectl logs -f'
alias klogp='kubectl logs --previous'
alias kevents='kubectl get events --sort-by=.metadata.creationTimestamp'

# Resource monitoring
alias ktop='kubectl top'
alias ktopn='kubectl top nodes'
alias ktopp='kubectl top pods'

# Quick functions
kexec() {
    kubectl exec -it $1 -- /bin/bash
}

kport() {
    kubectl port-forward $1 $2:$3
}

kwatch() {
    watch kubectl get $1
}

klogs() {
    kubectl logs -f deployment/$1
}

kscale() {
    kubectl scale deployment $1 --replicas=$2
}

# Export for use in shell
export -f kexec kport kwatch klogs kscale

echo "Kubectl aliases loaded! Use 'k' instead of 'kubectl'"
echo "Examples: kgp (get pods), kgs (get services), klog <pod> (logs)"