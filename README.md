# Zingo — Customer app (Flutter UI/UX demo) — Developed by Israr

Food delivery customer app, UI/UX only (backend not connected).
Splash video, onboarding with video, phone login + OTP, profile setup, location,
liquid-blob bottom bar, home (promo carousel, categories, Pro, popular, trending,
fastest, order again), explore (filters, sort, cuisines, map view), search (voice,
recent, popular, results), category page, restaurant (menu tabs, reviews, offers,
delivery/pickup), dish (sizes, extras, spice, note), bag (swipe delete + undo,
free-delivery meter, upsell, promo ZINGO50 / FREEDEL, tip, bill), checkout (map,
delivery speed, schedule, payment, slide to pay), order placed, live tracking
(moving scooter, steps, rider, PIN, cancel), rider chat, call, rate + tip,
orders + receipt, profile, personal info, addresses, payment cards (live card
preview + flip), favourites, wallet + points, vouchers, refer & earn, Zingo Pro,
notifications, settings, language, privacy, help center, support chat, report a
problem, about.

## First time (Termux)
    cd ~ && rm -rf ~/zingo ~/.zg && mkdir -p ~/.zg
    Z=$(ls -t ~/storage/downloads/Zingo_Customer*.zip | head -1) && unzip -o "$Z" -d ~/.zg
    cp -r ~/.zg/zingo_customer ~/zingo && cd ~/zingo
    git init -b main && git add -A && git commit -m "Zingo customer v1"
    gh repo create zingo --public --source=. --push

## Build + download APK
    cd ~/zingo && sleep 8; R=$(gh run list -L 1 --json databaseId -q '.[0].databaseId') && gh run watch $R --exit-status && rm -rf ~/storage/downloads/zingo_apk && gh run download $R -n app-apk -D ~/storage/downloads/zingo_apk

APK: Download/zingo_apk/app-release.apk

## If the build fails (error lines)
    cd ~/zingo && gh run view $(gh run list -L 1 --json databaseId -q '.[0].databaseId') --log-failed | grep -i "error" | head -30
