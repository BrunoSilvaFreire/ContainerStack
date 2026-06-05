mkdir -p ./logs

for service in containerd k3s; do
  since=$(systemctl show -p ActiveEnterTimestamp "${service}.service" --value)
  if [ -n "$since" ]; then
    sudo journalctl -xu "${service}.service" --since "$since" > "./logs/${service}.log"
  else
    sudo journalctl -xu "${service}.service" > "./logs/${service}.log"
  fi
done