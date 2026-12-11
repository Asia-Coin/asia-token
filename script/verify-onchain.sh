#!/usr/bin/env bash
# Compiles src/ASIACOIN.sol and checks that its runtime bytecode matches the
# code deployed at the ASIA address on Ethereum mainnet.
#
# The last bytes of solc output are a metadata hash (it changes with comments
# and file paths), so both sides are compared with that trailer removed.
#
# Usage: ETH_RPC_URL=https://... script/verify-onchain.sh
set -euo pipefail

ASIA=0xf519381791c03dd7666c142d4e49fd94d3536011
: "${ETH_RPC_URL:?set ETH_RPC_URL to an Ethereum mainnet RPC endpoint}"

strip_metadata() {
  local code=${1#0x}
  # The final 2 bytes give the length of the CBOR metadata block before them.
  local len=$((16#${code: -4}))
  echo "${code:0:$(( ${#code} - (len + 2) * 2 ))}"
}

local_code=$(forge inspect src/ASIACOIN.sol:ASIACOIN deployedBytecode)
chain_code=$(cast code "$ASIA" --rpc-url "$ETH_RPC_URL")

a=$(strip_metadata "$local_code")
b=$(strip_metadata "$chain_code")

echo "local runtime (no metadata): ${#a} hex chars, keccak $(cast keccak "0x$a")"
echo "chain runtime (no metadata): ${#b} hex chars, keccak $(cast keccak "0x$b")"

if [[ "$a" == "$b" ]]; then
  echo "MATCH: src/ASIACOIN.sol is the code running at $ASIA"
else
  echo "MISMATCH" >&2
  exit 1
fi
