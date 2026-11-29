# Create a namespace in the Cluster
create-namespace:
  kubectl create namespace 01--namespace-cli

# Apply the namespace configuration to the cluster
apply-namespace:
  kubectl apply -f namespace.yaml

# Delete the namespace (normal and declared)
delete-namespace:
  kubectl delete namespace 01--namespace-cli
  kubectl delete -f namespace.yaml


