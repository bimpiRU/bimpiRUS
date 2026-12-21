# bimpiRUS

Небольшой Bash-оркестратор для **авторизованной** разведки инфраструктуры. Объединяет DNS, Subfinder, Wafw00f, WhatWeb, а в активном режиме — Nmap и Nuclei. Metasploit используется только для поиска модулей, эксплуатация не запускается.

> Используйте инструмент только на своих системах или при наличии явного разрешения владельца. Проверьте область разрешённого тестирования до запуска.

## Что важно

- Не устанавливает пакеты и не вызывает `sudo` во время сканирования.
- Не меняет `/etc/tor/torrc`, не перезапускает Tor и не отключает аутентификацию ControlPort.
- Активный режим требует явного флага `--yes`.
- `--dry-run` показывает план без сетевых запросов.
- `--check` заранее показывает отсутствующие зависимости.
- Текстовые отчёты сохраняются в `reports/`.

## Установка

Поддерживаются Bash и утилиты Linux (Debian, Ubuntu, Kali и WSL). Установка в `/usr/local/bin` может запросить `sudo`:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/bimpiRU/bimpiRUS/main/install.sh)"
```

Либо без установки:

```bash
git clone https://github.com/bimpiRU/bimpiRUS.git
cd bimpiRUS
chmod +x bimpiRUS
./bimpiRUS --help
```

## Использование

```bash
# Проверить локальное окружение
bimpiRUS --check

# Показать план без сети и зависимостей
bimpiRUS -sQ example.com --dry-run

# Пассивная разведка и fingerprinting
bimpiRUS -sQ example.com

# Активное сканирование после проверки разрешения
bimpiRUS -sW example.com --yes
```

| Команда | Назначение |
| --- | --- |
| `-sQ DOMAIN` | Поддомены, DNS, WAF и веб-технологии |
| `-sW DOMAIN --yes` | Тихий режим + Nmap, Nuclei и поиск модулей Metasploit |
| `--dry-run` | Только план, без сети и создания отчёта |
| `--check` | Проверка зависимостей и Tor SOCKS |
| `-h`, `--help` | Справка |

По умолчанию используется Tor SOCKS `127.0.0.1:9050` и настроенный пользователем `proxychains4`/`proxychains`. Настройка Tor и списка прокси остаётся ответственностью пользователя.

## Зависимости

Обязательные: `bash`, `curl`, `host` (`dnsutils`), `timeout`, `wafw00f`, `whatweb`, `nc` для проверки локального Tor, `proxychains4` или `proxychains`, запущенный Tor. Для `-sW` также нужны `nmap` и `nuclei`.

Опциональные: `subfinder` для расширенного поиска поддоменов и `msfconsole` для поиска модулей. Скрипт сообщит, чего не хватает, но ничего не установит сам.

Для смены каталога отчётов:

```bash
BIMPIRUS_REPORT_DIR="$HOME/bimpiRUS-reports" bimpiRUS -sQ example.com
```

## Проверка изменений

```bash
bash -n bimpiRUS install.sh tests/test_cli.sh
bash tests/test_cli.sh
```

CLI-тесты используют справку, валидацию и `--dry-run`; сетевых запросов и установки пакетов они не выполняют.
