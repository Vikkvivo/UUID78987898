cat <<'EOF' > setup.sh
#!/bin/bash
set -e

# --- Phase 0: Basics ---
apt update && apt upgrade -y
apt install sudo
sudo apt update && sudo apt upgrade -y
apt install -y tmux

# --- Phase 1: Basics ---
sudo apt update && sudo apt install -y sudo
sudo apt update && sudo apt install -y python3 python3-venv python3-pip curl wget screen git lsof nano unzip iproute2 build-essential gcc g++

[ -f cuda.sh ] && rm cuda.sh
curl -o cuda.sh https://raw.githubusercontent.com/zunxbt/gensyn-testnet/main/cuda.sh
chmod +x cuda.sh
. ./cuda.sh

# --- Phase 2: Node + Yarn ---
sudo apt update && sudo apt install -y python3 python3-venv python3-pip curl wget screen git lsof
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt update && sudo apt install -y nodejs
curl -sS https://dl.yarnpkg.com/debian/pubkey.gpg | sudo apt-key add -
echo "deb https://dl.yarnpkg.com/debian/ stable main" | sudo tee /etc/apt/sources.list.d/yarn.list
sudo apt update && sudo apt install -y yarn

# --- Phase 3: Extra Node ---
apt update && apt install -y curl
curl -fsSL https://deb.nodesource.com/setup_lts.x | bash -
apt install -y nodejs
node -v
npm -v
npm install -g yarn
yarn -v

# --- Phase 4: Clone repo and setup ---
git clone https://github.com/gensyn-ai/rl-swarm.git

cd rl-swarm
python3 -m venv .venv
source .venv/bin/activate

# nvm setup before yarn
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
nvm install 20.18.0
nvm use 20.18.0
node -v

cd modal-login
yarn install
yarn upgrade
yarn add next@latest
yarn add viem@latest
cd ..

printf '\n' | read -p "Press Enter to continue..."

git stash
git pull

cd /workspace/rl-swarm/modal-login
sed -i "/import { Inter } from \"next\/font\/google\";/d;/const inter = Inter({ subsets: \[\"latin\"\] });/d;s/<body className={inter.className}>/<body>/" app/layout.tsx
sed -i "1i @import \"@fontsource/inter/index.css\";\n\nhtml, body {\n  font-family: \"Inter\", system-ui, sans-serif;\n}\n" app/globals.css
sed -i '1i import "@fontsource/inter/400.css";' /workspace/rl-swarm/modal-login/app/layout.tsx
sed -i '2i import "@fontsource/inter/700.css";' /workspace/rl-swarm/modal-login/app/layout.tsx

yarn add @fontsource/inter encoding pino-pretty

echo "All steps completed! You are now inside /workspace/rl-swarm/modal-login"

cd /workspace/rl-swarm/modal-login
source /workspace/rl-swarm/.venv/bin/activate

cd /workspace/rl-swarm/
source /workspace/rl-swarm/.venv/bin/activate
pip config set global.index-url https://pypi.org/simple
pip install gensyn-genrl==0.1.4 -i https://pypi.org/simple --trusted-host pypi.org

cd /workspace/rl-swarm/
exec bash
EOF

chmod +x setup.sh
./setup.sh
