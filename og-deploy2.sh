#!/usr/bin/env bash
# ophthalmology-group.online, грудень 2026: нові фото лікарів, нові лікарі (Баранник, Березнюк, Семенко),
# російську мову прибрано (старі адреси /ru/... ведуть на українські сторінки).
set -euo pipefail
RAW="https://raw.githubusercontent.com/GreSH1i/my-website/deploy"
P=/var/www/oftam_center_dnipro_new; D="$P/dist"
OK="55c5427852bd37447a21a6f8816bc868020d1906d77f5aaff11fdb92bc47da97 202a3f2f8e5cd933d05a5abba4ba89305c04092efc34aa34b759e25ba5c971e9 5c515cf218e82ea30e4184c33bbea1c9c2357069daabf852173dd3d3dc6c006f"
NEW="1d009877b606f6ea2ab6c0d30da98e1dd2dcbbaa095fb9196a9bfe5b7a320f46"
[ -d "$D" ] && [ -f "$P/package.json" ] || { echo "!! Не знайдено $D. Нічого не змінено."; exit 1; }
manifest() { python3 - "$1" <<'PY'
import os,sys,hashlib
L=sys.argv[1]; h=hashlib.sha256()
for root,_,files in sorted(os.walk(L)):
    for f in sorted(files):
        p=os.path.join(root,f); r=os.path.relpath(p,L)
        h.update((r+' '+hashlib.sha256(open(p,'rb').read()).hexdigest()+'\n').encode())
print(h.hexdigest())
PY
}
echo "==> Перевіряю поточну версію сайту..."
CUR=$(manifest "$D")
[ "$CUR" = "$NEW" ] && { echo "==> Оновлення вже встановлене. Нічого не змінено."; exit 0; }
if ! echo " $OK " | grep -q " $CUR " && [ "${FORCE:-0}" != "1" ]; then
  echo "!! Файли сайту не такі, як я очікував (хтось їх змінював?). Нічого не змінено. Надішліть цей вивід розробнику."; exit 2
fi
echo "$OK" | cut -d' ' -f1 | grep -q "$CUR" && echo "    (листопадове оновлення ще не було встановлене — воно увійде в це)"

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
echo "==> Завантажую нову версію (~19 МБ)..."
curl -fsSL "$RAW/og2-dist.tar.gz" -o "$TMP/dist.tgz"
curl -fsSL "$RAW/og2-src.tar.gz" -o "$TMP/src.tgz"
mkdir "$TMP/dist" && tar xzf "$TMP/dist.tgz" -C "$TMP/dist" --no-same-owner
[ "$(manifest "$TMP/dist")" = "$NEW" ] || { echo "!! Завантажений архів пошкоджений. Нічого не змінено."; exit 3; }

STAMP=$(date +%Y%m%d-%H%M%S); BK="/root/og-backup-$STAMP"; mkdir -p "$BK"
echo "==> Резервна копія: $BK"
( cd "$P" && tar czf "$BK/src-before.tar.gz" src astro.config.mjs )
OWN=$(stat -c '%U:%G' "$D"); SOWN=$(stat -c '%U:%G' "$P/package.json")

echo "==> Оновлюю сайт..."
cp -a "$TMP/dist" "$P/dist.new"; chown -R "$OWN" "$P/dist.new"; chmod 755 "$P/dist.new"
mv "$D" "$BK/dist" && mv "$P/dist.new" "$D"
rm -rf "$P/src" && tar xzf "$TMP/src.tgz" -C "$P" --no-same-owner && chown -R "$SOWN" "$P/src" "$P/astro.config.mjs" "$P/public/images"

echo "==> Перевірка..."
echo "    Сторінок: $(find "$D/uk" "$D/en" -name index.html | wc -l) (uk+en), GTM: $(grep -rl GTM-KD8Q4DQZ "$D/uk" "$D/en" | wc -l)"
grep -q '/ru/' <(grep -o 'href="/ru/[^"]*"' "$D/uk/index.html") && echo "!! RU ще є" || echo "    Перемикач RU: прибрано"
ls "$D/images/doctors/"*-2026.jpg | wc -l | xargs echo "    Нових фото лікарів:"
echo
echo "ГОТОВО. Відкат, якщо знадобиться:"
echo "  rm -rf $D && mv $BK/dist $D && cd $P && rm -rf src && tar xzf $BK/src-before.tar.gz"
