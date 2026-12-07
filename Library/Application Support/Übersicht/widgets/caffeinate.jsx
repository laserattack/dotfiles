export const refreshFrequency = 5000;

export const command = `
/usr/bin/pgrep -x caffeinate >/dev/null
STATUS=$?
case "$STATUS" in
  0) echo "RUNNING" ;;
  1) echo "STOPPED" ;;
  *) echo "UNKNOWN" ;;
esac
`;

export const className = `
  top: 157px;
  left: 16px;
  width: 270px;
  color: #fff;
  font-family: -apple-system, BlinkMacSystemFont, sans-serif;
`;

export const render = ({ output, error }) => {
  const status = (output || "").trim();
  const known = !error && ["RUNNING", "STOPPED"].includes(status);
  const running = status === "RUNNING";
  const color = known && running ? "#36d987" : "#999";

  return (
    <div
      style={{
        background: "#292929",
        padding: "20px",
        borderRadius: "28px",
        boxSizing: "border-box",
        display: "flex",
        alignItems: "center",
        gap: 12,
      }}
    >
      <span
        style={{
          width: 10,
          height: 10,
          flexShrink: 0,
          borderRadius: "50%",
          background: color,
          boxShadow: `0 0 8px ${color}44`,
        }}
      />
      <div style={{ flex: 1, fontSize: 16, fontWeight: 500 }}>Caffeinate</div>
      <span style={{ fontSize: 14, fontWeight: 600, color }}>
        {known ? (running ? "On" : "Off") : "N/A"}
      </span>
    </div>
  );
};
