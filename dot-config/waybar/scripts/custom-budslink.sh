#!/usr/bin/zsh

# Waybar module to interface with https://github.com/maniacx/BudsLink
# The goal of this module is to display and control the Noise control setting
# for my Sony WH-1000XM4. This will be achived using qdbus and jq.

# This function gets the state of the headset and formats and prints it for
# waybar it is run by default.
get_state() {
    qdbus io.github.maniacx.BudsLink \
        /io/github/maniacx/BudsLink/Devices/hci0/dev_80_99_E7_46_BD_80 \
        io.github.maniacx.BudsLink.Device.State | 
        jq --unbuffered --compact-output '{
            text: (
                {
                    "1":"󰩅",
                    "2":"",
                    "3":"󱫮"
                }[.toggle1State | tostring]
            ),

            tooltip: "Noise control: \(
                {
                    "1":"off",
                    "2":"ambient",
                    "3":"ANC"
                }[.toggle1State | tostring]
            )"
        }'
}

# Call this function to update the noise_control setting it has one argument.
# If the argument is a number that noise control option option will be applyed.
# Where the Noise control options are: 
#   1: off
#   2: Ambient
#   3: ANC (Active Noise Cancellation)
#
# If the argument is an plus (+) or minus (-) sing the noise control option will
# respectively be cycled forward or backward.
noise_control() {
    if [[ $1 == + ]]; then
        setting=$(qdbus io.github.maniacx.BudsLink \
            /io/github/maniacx/BudsLink/Devices/hci0/dev_80_99_E7_46_BD_80 \
            io.github.maniacx.BudsLink.Device.State | 
            jq '{"1":2, "2":3, "3":1}[.toggle1State | tostring]')
    fi

    if [[ $1 == - ]]; then
        setting=$(qdbus io.github.maniacx.BudsLink \
            /io/github/maniacx/BudsLink/Devices/hci0/dev_80_99_E7_46_BD_80 \
            io.github.maniacx.BudsLink.Device.State | 
            jq '{"1":3, "2":1, "3":2}[.toggle1State | tostring]')
    fi

    if [[ $1 != *[+-]* ]]; then
        setting=$1
    fi

    qdbus io.github.maniacx.BudsLink \
        /io/github/maniacx/BudsLink/Devices/hci0/dev_80_99_E7_46_BD_80 \
        io.github.maniacx.BudsLink.Device.UiAction toggle1State $setting
}

# Parse the cli opts when none given run get_state otherwise run the command.
if [[ $# -eq 0 ]]; then
    get_state
else
    case $1 in
        off)           noise_control 1 ;;
        ambient)       noise_control 2 ;;
        anc)           noise_control 3 ;;
        -)             noise_control - ;;
        +)             noise_control + ;;
        state)         get_state       ;;
    esac
fi

