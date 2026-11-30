---
permalink: /home-assistant/
excerpt: home-assistant notes via Proxmox
collection: learning
categories:
  - software_engineering
  - learning
tags:
  - home-assistant
  - proxmox
  - linux
  - vm
---


# Considerations

The way I see the most optimal setup is to have several dedicated VMs:

1. for Home Assistant OS (HAOS gives you convenient add-on system, unlike Docker);
1. for Linux to host IoT stack (your DB, Grafana and other services);

and then use the Home Assistant integration to connect to your other devices VMs. This way, you can have a single point of entry for all of your devices, and you can use the Home Assistant UI to control them.

# Action Plan

- [x] Install Proxmox(refer my notes on [Proxmox]({% link _learning/2023-04-22-proxmox.md %}))
- [x] [Install HAOS on a VM](#install-haos);
- [x] Install Linux on a VM [Refer Debian Proxmox]({% link _learning/2023-04-22-proxmox.md %});
- [x] First Automations:
  - [x] Create simple automation to turn on/off a light;
  - [x] Create simple automation to notify on done laundry
- [ ] Install InfluxDB on Linux VM;
- [ ] Install Grafana on Linux VM;
- [ ] Install Mosquitto on Linux VM;
- [ ] Install Node-RED on Linux VM;
- [x] Install Zigbee2MQTT on Linux VM;

---

# Install HAOS on a Proxmox VM

[before you start, install Proxmox]({% link _learning/2023-04-22-proxmox.md %})

[Great video tutorial on how to install HAOS on Proxmox](https://www.youtube.com/watch?app=desktop&v=1Un4zJJWUTE)

# Notes / Tips

## Get the correct image

[make sure you get specific Proxmox image, not just x86 install or other VM image via this link](https://www.home-assistant.io/installation/alternative)

## Copy the image to the VM and create a VM(follow video tutorial)

use `rsync`, `scp` - refer my SSH notes

```sh
qm importdisk 100 /root/haos_image local-lvm --format qcow2
```

# Automations

- [x] Trigger on power dropping below 3-8W for 3-5minutes, no conditions, and action to notify on the phone / blink the lights / etc

# Chat Bots

## OpenAI extended prompt

{% gist 5a5978180f7a6bc50818164fa453efcb %}




# MQTT co2 sensirion
vscode - edit sensors under mqtt

# Bluetooth
in terminal

```bash
bluetoothctl list                # Bluetooth adapters
bluetoothctl devices Paired      # devices paired on the default adapter
pactl list sinks short           # which bluez_sink is active right now


bluetoothctl trust 53:4A:52:90:00:D7
bluetoothctl connect 53:4A:52:90:00:D7
sleep 5
pactl set-default-sink bluez_sink.53_4A_52_90_00_D7.a2dp_sink
pactl list sinks short    # should now list the bluez_sink

```