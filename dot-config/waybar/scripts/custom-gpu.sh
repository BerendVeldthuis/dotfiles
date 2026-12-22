#!/bin/bash


amd-smi metric --json | jq --unbuffered --compact-output '
  .gpu_data[0] | {
    text: ([
      "\(.usage.gfx_activity.value)󰏰",
      "󰍛\(((.mem_usage.used_vram.value / .mem_usage.total_vram.value) * 100) | round)󰏰"
    ] | join(" ")),
    "tooltip": ([
        "󰔏\(.temperature.hotspot.value)󰔄",
        "󰍛\(.mem_usage.used_vram.value)MB󰿟16GB",
        "󰈐\(.fan.usage.value)󰏰",
        "󱩗\(.power.socket_power.value)W"
        ] | join("\n"))
  }'

