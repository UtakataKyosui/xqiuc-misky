# リポジトリ内の .postgres/ にデータを置く、開発専用の PostgreSQL。
# 127.0.0.1 だけで待ち受け、.env.example の DATABASE_URL にそのまま接続できる。
{
  postgresql,
  writeShellScriptBin,
}:
let
  dataDir = ''
    data="$(git rev-parse --show-toplevel)/.postgres"
  '';
in
{
  start = writeShellScriptBin "pg-start" ''
    set -eu
    ${dataDir}
    if [ ! -f "$data/PG_VERSION" ]; then
      ${postgresql}/bin/initdb --pgdata="$data" --username=postgres --auth=trust --encoding=UTF8 --no-locale
    fi
    ${postgresql}/bin/pg_ctl --pgdata="$data" --log="$data/server.log" --wait \
      --options="-c listen_addresses=127.0.0.1 -c unix_socket_directories=" start
  '';

  stop = writeShellScriptBin "pg-stop" ''
    set -eu
    ${dataDir}
    ${postgresql}/bin/pg_ctl --pgdata="$data" --wait stop
  '';
}
