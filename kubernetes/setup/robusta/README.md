# Robusta

```bash
kubectl create namespace robusta

helm repo add robusta https://robusta-charts.storage.googleapis.com
helm repo update
helm upgrade --install robusta robusta/robusta -n robusta -f robusta.values.yaml
```
