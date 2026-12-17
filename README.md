Практическая работа №13. Packer и Ansible

Шаг 1. Сборка образа

Делала в Yandex Cloud на Ubuntu 24.04. В build.yml подключила роль web. Она ставит Python, Flask, Gunicorn и nginx, копирует приложение и конфиги

Для запуска нужны Packer, Ansible, yc и ssh. В командах и в inventory.yml надо заменить `university` на свой профиль, а в `ssh_key` указать путь к закрытому ключу.

Взяла подсеть в ru-central1-a и группу безопасности из той же сети. Для своего ip открыла порты 22 и 80. Ещё нужен выход в интернет, чтобы скачать пакеты

```bash
export PKR_VAR_folder_id="$(yc --profile university config get folder-id)"
export PKR_VAR_zone=ru-central1-a
export PKR_VAR_subnet_id="<ID подсети>"
export PKR_VAR_security_group_id="<ID группы безопасности>"

packer init .
packer validate .
YC_TOKEN="$(yc --profile university iam create-token)" packer build .
```

```text
==> yandex.flask: Provisioning with Ansible...
==> yandex.flask: default                    : ok=9    changed=6    unreachable=0    failed=0
--> yandex.flask: A disk image was created: pr13-pmi-kolesova-20261217194214 (id: fd86fqm99ihj9m08koc1)
```

Шаг 2. Запуск виртуалки

В deploy.yml беру id образа из manifest.json и создаю из него виртуалку. Ansible ждёт, пока можно будет подключиться по ssh, запускает обе службы и включает автозапуск. Запросы на порт 80 принимает nginx и передаёт их Gunicorn на `127.0.0.1:8000`.

```bash
ansible-playbook -i inventory.yml deploy.yml -e check_reboot=true
```

У загрузочного диска тот же id образа, что выдал Packer. После перезагрузки всё поднялось само, в ответе опять 200

```text
"msg": "VM fhmmdtp4o521sfjvb0cn, диск fhm3jurnt8omeaq0vlgn, образ fd86fqm99ihj9m08koc1"
HTTP 200, nginx/1.24.0 (Ubuntu)
TASK [Перезагрузить ВМ и дождаться нового запуска]
changed: [lab13]
HTTP 200, nginx/1.24.0 (Ubuntu)
```

Шаг 3. Повторный запуск

```bash
ansible-playbook -i inventory.yml deploy.yml
yc --profile university compute instance list
curl -i "http://<публичный IP ВМ>/"
```

```text
TASK [Создать ВМ, если её ещё нет]
skipping: [localhost]
"msg": "VM fhmmdtp4o521sfjvb0cn, диск fhm3jurnt8omeaq0vlgn, образ fd86fqm99ihj9m08koc1"
lab13                      : ok=5    changed=0    unreachable=0    failed=0
localhost                  : ok=8    changed=0    unreachable=0    failed=0

HTTP/1.1 200 OK
Server: nginx/1.24.0 (Ubuntu)
<h1>Sonya Kolesova, PMI</h1><p>Flask на fhmmdtp4o521sfjvb0cn</p>
```

При повторном запуске Ansible пропустил создание ВМ. У виртуалки остался тот же id, страница открывается.
