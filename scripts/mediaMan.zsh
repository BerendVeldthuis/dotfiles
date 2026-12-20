#!/usr/bin/zsh

# Get the names of all available audio outputs feed them to rofi in dmenu mode
# Save the output name.
targetName=$(pw-dump | jq -r '.[] | select(.type == "PipeWire:Interface:Node") |
    select(.info.props."media.class" == "Audio/Sink") |
    .info.props."node.description"' |
    rofi -dmenu -p "Audio output")

# Use the output name we got find the associated ID.
targetId=$(pw-dump | jq --arg targetName "$targetName" -r '.[] |
    select(.type == "PipeWire:Interface:Node") |
    select(.info.props."media.class" == "Audio/Sink") |
    select(.info.props."node.description" == $targetName) | .info.props."object.id"')

wpctl set-default $targetId

