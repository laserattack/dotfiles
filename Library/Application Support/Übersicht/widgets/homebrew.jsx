export const refreshFrequency = 60000;

export const command = `
# Last successful Homebrew upgrade
STAMP="$HOME/.homebrew-last-upgrade"

if [ -f "$STAMP" ]; then
  LAST=$(cat "$STAMP" 2>/dev/null)
  NOW=$(date +%s)

  case "$LAST" in
    ''|*[!0-9]*)
      echo "BREW|0|UNKNOWN"
      ;;
    *)
      if [ "$LAST" -le "$NOW" ]; then
        # Compare local calendar dates, independent of elapsed hours and DST.
        LAST_DATE=$(date -r "$LAST" +%Y-%m-%d)
        NOW_DATE=$(date -r "$NOW" +%Y-%m-%d)
        LAST_DAY=$(TZ=UTC date -j -f "%Y-%m-%d %H:%M:%S" "$LAST_DATE 00:00:00" +%s)
        NOW_DAY=$(TZ=UTC date -j -f "%Y-%m-%d %H:%M:%S" "$NOW_DATE 00:00:00" +%s)
        DAYS=$(( (NOW_DAY - LAST_DAY) / 86400 ))
        MINUTES=$(( (NOW - LAST) / 60 ))
        echo "BREW|$DAYS|OK|$MINUTES"
      else
        echo "BREW|0|UNKNOWN"
      fi
      ;;
  esac
else
  echo "BREW|0|NEVER"
fi
`;

export const className = `
  top: 15px;
  left: 16px;
  width: 270px;
  color: #fff;
  font-family: -apple-system, BlinkMacSystemFont, sans-serif;
`;

const colors = {
  green: "#36d987",
  yellow: "#ffbd59",
  red: "#ff606b",
  muted: "#999",
};

const statusDot = (color) => ({
  width: 10,
  height: 10,
  flexShrink: 0,
  borderRadius: "50%",
  background: color,
  boxShadow: `0 0 8px ${color}44`,
});

const HomebrewRow = ({ days, status, totalMinutes }) => {
  const known = status === "OK";
  const count = Number(days);
  const elapsedDays = Math.floor(totalMinutes / 1440);
  const hours = Math.floor(totalMinutes / 60) % 24;
  const minutes = totalMinutes % 60;
  const duration = elapsedDays > 0
    ? `${elapsedDays}d ${hours}h ${minutes}m`
    : hours > 0
      ? `${hours}h ${minutes}m`
      : `${minutes}m`;

  const color = !known
    ? colors.muted
    : count <= 14
      ? colors.green
      : count <= 20
        ? colors.yellow
        : colors.red;

  return (
    <div
      style={{
        display: "flex",
        alignItems: "center",
        gap: 12,
      }}
    >
      <span style={statusDot(color)} />

      <div style={{ flex: 1, fontSize: 16, fontWeight: 500 }}>Homebrew</div>

      <span
        style={{
          fontSize: 14,
          fontWeight: 600,
          color,
        }}
      >
        {known ? duration : "N/A"}
      </span>
    </div>
  );
};

export const render = ({ output, error }) => {
  const brewLine = (output || "").trim().split("\n")
    .find(line => line.startsWith("BREW|"));
  const [, days, status, totalMinutes] = !error && brewLine
    ? brewLine.split("|")
    : ["BREW", "0", "UNKNOWN"];

  return (
    <div
      style={{
        background: "#292929",
        padding: "20px",
        borderRadius: "28px",
        boxSizing: "border-box",
      }}
    >
      <HomebrewRow days={days} status={status} totalMinutes={Number(totalMinutes)} />
    </div>
  );
};
