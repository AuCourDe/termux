#!/data/data/com.termux/files/usr/bin/bash
set -e

### CONFIG ###
BASE_DIR="$HOME/llama"
LLAMA_DIR="$BASE_DIR/llama.cpp"
BUILD_DIR="$LLAMA_DIR/build"
MODEL_DIR="$BASE_DIR/models"

MODEL_URL="https://huggingface.co/gguf-org/fara-7b-gguf/resolve/main/fara-7b-q4_k_m.gguf"
MMPROJ_URL="https://huggingface.co/gguf-org/fara-7b-gguf/resolve/main/mmproj-fara-7b-q8_0.gguf"

MODEL_FILE="$MODEL_DIR/fara-7b-q4_k_m.gguf"
MMPROJ_FILE="$MODEL_DIR/mmproj-fara-7b-q8_0.gguf"

### DEPENDENCIES ###
echo "==> Sprawdzanie zależności..."
pkg install -y git cmake clang wget

mkdir -p "$BASE_DIR" "$MODEL_DIR"

### LLAMA.CPP ###
if [ ! -d "$LLAMA_DIR" ]; then
  echo "==> Klonuję llama.cpp..."
  git clone https://github.com/ggerganov/llama.cpp.git "$LLAMA_DIR"
else
  echo "==> llama.cpp już istnieje"
fi

if [ ! -f "$BUILD_DIR/bin/llama-cli" ]; then
  echo "==> Buduję llama.cpp..."
  mkdir -p "$BUILD_DIR"
  cd "$BUILD_DIR"
  cmake .. -DLLAMA_NATIVE=ON
  cmake --build . --config Release -j$(nproc)
else
  echo "==> llama.cpp już zbudowane"
fi

### MODELS ###
cd "$MODEL_DIR"

if [ ! -f "$MODEL_FILE" ]; then
  echo "==> Pobieram model Fara 7B..."
  wget -O "$MODEL_FILE" "$MODEL_URL"
else
  echo "==> Model Fara 7B już istnieje"
fi

if [ ! -f "$MMPROJ_FILE" ]; then
  echo "==> Pobieram plik mmproj..."
  wget -O "$MMPROJ_FILE" "$MMPROJ_URL"
else
  echo "==> Plik mmproj już istnieje"
fi

### RUN ###
echo
echo "==> Uruchamiam Fara 7B (llama.cpp)..."
echo "Ctrl+C aby zakończyć"
echo

cd "$BUILD_DIR/bin"

./llama-cli \
  -m "$MODEL_FILE" \
  --mmproj "$MMPROJ_FILE" \
  -c 4096 \
  -t $(nproc) \
  --color \
  --interactive \
  --prompt "Jesteś pomocnym asystentem. Odpowiadaj po polsku.\n\nUżytkownik: "
