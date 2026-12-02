#!/usr/bin/env bash
# Коротка команда для консолі хостингу: оновлення ophthalmology-group.online + діагностика входу SSH (лише читання).
curl -fsSL https://raw.githubusercontent.com/GreSH1i/my-website/deploy/og-deploy2.sh | bash
echo
echo "==== SSH: як дозволено входити ===="
sshd -T 2>/dev/null | grep -E "^(passwordauthentication|pubkeyauthentication|permitrootlogin) "
grep -rn -i "PasswordAuthentication" /etc/ssh/sshd_config /etc/ssh/sshd_config.d/ 2>/dev/null
echo "Ключів у /root/.ssh/authorized_keys: $(grep -c . /root/.ssh/authorized_keys 2>/dev/null || echo 0)"
ls -la --time-style=long-iso /etc/ssh/sshd_config /etc/ssh/sshd_config.d/ /root/.ssh/authorized_keys 2>/dev/null
echo "==== Останні входи ===="
last -n 8 -i 2>/dev/null | head -10
