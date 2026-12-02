# ShopDropDown

<!-- on local -->
docker build --platform linux/amd64 -t nfcdjobo/vitalis:latest .
docker push nfcdjobo/vitalis:latest

<!-- on vps -->
cd /var/www/vitalis
sudo docker compose pull web
sudo docker compose up -d

sudo docker exec vitalis php artisan migrate:fresh --force --seed
