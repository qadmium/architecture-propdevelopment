# Task4
### Поднять пустой minikube

```bash
minikube start
kubectl config use-context minikube
```

## Запуск

```bash
chmod +x Task4/*.sh

./Task4/01-create-users.sh
./Task4/02-create-roles.sh
./Task4/03-bind-users-to-roles.sh
```

После первого скрипта появятся контексты:
- `minikube-viewer`
- `minikube-platform`
- `minikube-security`

## Проверка прав

### viewer

```bash
kubectl --context minikube-viewer auth can-i list pods -n propdevelopment
kubectl --context minikube-viewer auth can-i get secrets -n propdevelopment
```

первое должно быть: `yes`, потом `no`

### platform

```bash
kubectl --context minikube-platform auth can-i create deployments -n propdevelopment
kubectl --context minikube-platform auth can-i get secrets -n propdevelopment
```

первое должно быть: `yes`, потом `no`

### security

```bash
kubectl --context minikube-security auth can-i get secrets -n propdevelopment
```

первое должно быть: `yes`

## роли и биндинги

```bash
kubectl get ns propdevelopment
kubectl get clusterrole propdev-viewer propdev-platform propdev-secret-reader
kubectl get rolebinding -n propdevelopment
```
