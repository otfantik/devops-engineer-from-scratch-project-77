# Инфраструктура как код

[![hexlet-check](https://github.com/otfantik/devops-engineer-from-scratch-project-77/actions/workflows/hexlet-check.yml/badge.svg)](https://github.com/otfantik/devops-engineer-from-scratch-project-77/actions)

Автоматизация создания инфраструктуры проекта через Terraform и Ansible.

Учебный проект Хекслета: https://ru.hexlet.io/programs/devops-engineer-from-scratch

## Стек

- **Terraform** — управление инфраструктурой в Yandex Cloud (VM, ALB, VPC, Security Groups, DataDog).
- **Ansible** — конфигурация серверов, деплой приложения, установка агентов мониторинга.
- **Docker** — приложение `traefik/whoami`, запущенное на VM.
- **Yandex Cloud** — облачный провайдер (S3 backend, Certificate Manager).
- **DataDog** — мониторинг и синтетические тесты.
- **Upmon** — мониторинг доступности (Dead Man's Switch).

## Ссылки на задеплоенное приложение

- **Приложение:** [https://project77.techease.ru/](https://project77.techease.ru/)
- **Мониторинг (Upmon):** [https://upmon.net/cbce941e-5a06-427f-aaa2-0d10d5fa11b4](https://upmon.net/cbce941e-5a06-427f-aaa2-0d10d5fa11b4)

## Предварительная настройка

Перед началом работы убедитесь, что у вас установлены `terraform`, `ansible`, `yc` CLI, а также настроен сервисный аккаунт Yandex Cloud и создан S3-бакет для хранения состояния Terraform.

### Клонируйте репозиторий:
   ```
   git clone https://github.com/otfantik/devops-engineer-from-scratch-project-77.git
   cd devops-engineer-from-scratch-project-77
   ```
## Настройка секретов (Ansible Vault):
Секреты в проекте зашифрованы. Вам нужно создать свой файл с паролем и зашифровать свои данные.

### Создайте файл с паролем Vault (никому не показывайте его)
```
echo "ваш_пароль" > ansible/.vault_pass
chmod 600 ansible/.vault_pass
```
### Отредактируйте секреты (вставьте свои ключи от Yandex, DataDog и др.)
```
ansible-vault edit ansible/secrets.yml --vault-password-file ansible/.vault_pass
```
## Создание ключа сервисного аккаунта Yandex:
### Для работы Terraform нужен ключ сервисного аккаунта (с правами на создание VM, S3 и Certificate Manager):

```
yc iam key create --service-account-id <ваш_sa_id> --output ansible/sa-key.json
```
### Создание SSL-сертификата (Ручной шаг):
Для HTTPS-балансировщика используется валидный сертификат из Yandex Certificate Manager.

Перейдите в Yandex Cloud Console -> Certificate Manager.
Создайте сертификат типа Managed (Управляемый) для вашего домена.
Пройдите валидацию домена (добавьте TXT-запись у вашего DNS-провайдера).
После получения статуса Issued скопируйте ID сертификата.
Вставьте этот ID в переменную certificate_id в файле terraform/variables.tf (или передайте через TF_VAR_certificate_id).

### Экспорт переменных окружения:
Перед запуском обязательно экспортируйте путь к ключу сервисного аккаунта и ваш публичный SSH-ключ:

```
export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"
export YC_SERVICE_ACCOUNT_KEY_FILE="$PWD/ansible/sa-key.json"
```
## Разворачивание инфраструктуры (Terraform)

Сгенерируйте файлы переменных из Ansible Vault:

```
make secrets
```
Инициализируйте Terraform и примените конфигурацию:

```
make init
make plan
make apply
```
После этого Terraform выведет IP-адрес балансировщика (outputs).

## Деплой приложения (Ansible)

Установите зависимости (коллекции и роли):

```
make deps
```
Проверьте доступность серверов:

```
make ping
```
Подготовьте серверы (установка Docker):

```
make prepare
```
Задеплойте приложение:

```
make deploy
```
Установите и настройте агент DataDog:

```
make monitoring
```
Удаление инфраструктуры

```
make destroy
```
---

<details>
<summary>Автоматические тесты Хекслета</summary>

Тесты запускаются на каждый коммит. За запуск отвечает файл `.github/workflows/hexlet-check.yml` — не удаляйте и не переименовывайте ни его, ни репозиторий.

</details>

## О Хекслете

[Хекслет](https://ru.hexlet.io/) — школа программирования: авторские программы обучения с практикой, поддержкой наставников и реальными проектами, которые остаются в резюме. Этот репозиторий — один из таких проектов.
