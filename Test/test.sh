#!/bin/bash

echo "Insert MIDIThru into a host"
read key

( set -x ; sendmidi dev "IAC 1" ch 3 pp 62 127 )
( set -x ; sendmidi dev "IAC 1" ch 4 cp 52 00 )
( set -x ; sendmidi dev "IAC 1" ch 5 pb 55 00 )
( set -x ; sendmidi dev "IAC 1" ch start )
( set -x ; sendmidi dev "IAC 1" ch stop )
( set -x ; sendmidi dev "IAC 1" ch cont )
( set -x ; sendmidi dev "IAC 1" syx hex 7e 7f 09 01 )
( set -x ; sendmidi dev "IAC 1" syx hex 7e 7f 00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 )
( set -x ; sendmidi dev "IAC 1" ch mc )
( set -x ; sendmidi dev "IAC 1" ch as )
( set -x ; sendmidi dev "IAC 1" ch tun )
( set -x ; sendmidi dev "IAC 1" ch spp 12345 )
( set -x ; sendmidi dev "IAC 1" ch ss 44 )

echo "Check system events"
read key

for i in {30..90}
do
    ( set -x ; sendmidi dev "IAC 1" ch 1 on $i 64 )
    ( set -x ; sendmidi dev "IAC 1" ch 1 off $i 88 )
done

echo "Check note on and off events"
read key

for i in {30..90}
do
    ( set -x ; sendmidi dev "IAC 1" ch 10 pc $i )
done

echo "Check program change events"
read key

for i in {0..127}
do
    num=$((127 - $i))
    ( set -x ; sendmidi dev "IAC 1" ch 16 cc $i $num )
done

echo "Check control change events"
read key

echo "Test complete!"

