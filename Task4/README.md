# Task4

## Поднять пустой minikube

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
- `minikube-manager` — менеджер (группа `propdev-managers`)
- `minikube-developer` — разработчик (группа `propdev-developers`)
- `minikube-infosec` — специалист по ИБ (группа `propdev-infosec`)

## Проверка прав

### manager (менеджер — только просмотр)

```bash
kubectl --context minikube-manager auth can-i list pods -n propdevelopment
# yes

kubectl --context minikube-manager auth can-i create deployments -n propdevelopment
# no

kubectl --context minikube-manager auth can-i get secrets -n propdevelopment
# no
```

### developer (разработчик — управление ресурсами, без секретов)

```bash
kubectl --context minikube-developer auth can-i create deployments -n propdevelopment
# yes

kubectl --context minikube-developer auth can-i delete pods -n propdevelopment
# yes

kubectl --context minikube-developer auth can-i get secrets -n propdevelopment
# no
```

### infosec (специалист по ИБ — просмотр + секреты)

```bash
kubectl --context minikube-infosec auth can-i list pods -n propdevelopment
# yes

kubectl --context minikube-infosec auth can-i get secrets -n propdevelopment
# yes

kubectl --context minikube-infosec auth can-i create deployments -n propdevelopment
# no
```

## Роли и биндинги

```bash
kubectl get ns propdevelopment
kubectl get clusterrole propdev-viewer propdev-operator propdev-secret-reader
kubectl get rolebinding -n propdevelopment
```
