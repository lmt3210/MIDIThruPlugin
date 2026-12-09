// 
// ViewerEvent.mm
//
// Copyright (c) 2020-2026 Larry M. Taylor
//
// This software is provided 'as-is', without any express or implied
// warranty. In no event will the authors be held liable for any damages
// arising from the use of this software. Permission is granted to anyone to
// use this software for any purpose, including commercial applications, and
// to alter it and redistribute it freely, subject to 
// the following restrictions:
//
// 1. The origin of this software must not be misrepresented; you must not
//    claim that you wrote the original software. If you use this software
//    in a product, an acknowledgment in the product documentation would be
//    appreciated but is not required.
// 2. Altered source versions must be plainly marked as such, and must not be
//    misrepresented as being the original software.
// 3. This notice may not be removed or altered from any source
//    distribution.
//

#import "ViewerEvent.h"

@implementation LTViewerEvent

- (id)initWithEvent:(struct LTMonitorEvent)event
{
    if ((self = [super init]))
    {
        Byte eStatus = event.data[0];
        Byte eData1 = event.data[1];
        Byte eData2 = event.data[2];
        int hexLength = 0;
        self.status = @"";
        self.data1 = @"";
        self.data2 = @"";
        self.channel = [NSString stringWithFormat:@"    %d",
                        ((eStatus & MIDI_CHNLNUM) + 1)];
        self.length = [NSString stringWithFormat:@"     %d", event.length];
        
        char str[50] = { '\0' };
        char str2[50] = { '\0' };
        Byte message = eStatus & MIDI_CHNLMASK;

        switch (message)
        {
            case MIDI_NOTE_ON:
                hexLength = 3;
                self.status = @"Note On";
                snprintf(str, 30, "%d (%s%d)", eData1,
                         noteName[event.data[1] % 12],
                         ((eData1 - 12) / 12));
                self.data1 = [NSString stringWithFormat:@"%s", str];
                self.data2 = [NSString stringWithFormat:@"%d", eData2];
                break;
            case MIDI_NOTE_OFF:
                hexLength = 3;
                self.status = @"Note Off";
                snprintf(str, 30, "%d (%s%d)", eData1,
                         noteName[eData1 % 12],
                        ((eData1 - 12) / 12));
                self.data1 = [NSString stringWithFormat:@"%s", str];
                self.data2 = [NSString stringWithFormat:@"%d", eData2];
                break;
            case MIDI_AFTER_TOUCH:
                hexLength = 3;
                self.status = @"Aftertouch";
                snprintf(str, 30, "%s%d", noteName[eData1 % 12],
                        ((eData1 - 12) / 12));
                self.data1 = [NSString stringWithFormat:@"%s", str];
                self.data2 = [NSString stringWithFormat:@"%d", eData2];
                break;
            case MIDI_CONTROL_CHANGE:
                hexLength = 3;
                self.status = @"Control";
                snprintf(str, 30, "%s", ccList[eData1 & 0x7f]);
                self.data1 = [NSString stringWithFormat:@"%d (%s)",
                              eData1, str];
                self.data2 = [NSString stringWithFormat:@"%d", eData2];
                break;
            case MIDI_SET_PROGRAM:
                hexLength = 2;
                self.status = @"Program Change";
                self.data1 = [NSString stringWithFormat:@"%d", (eData1 + 1)];
                break;
            case MIDI_SET_PRESSURE:
                hexLength = 2;
                self.status = @"Poly Aftertouch";
                self.data1 = [NSString stringWithFormat:@"%d", eData1];
                break;
            case MIDI_PITCH_WHEEL:
                hexLength = 3;
                self.status = @"Pitch Wheel";
                self.data1 = [NSString stringWithFormat:@"%d      ",
                              (eData1 + (256 * eData2)) - 16384];
                break;
            case MIDI_SYSTEM_MSG:
                
                switch (eStatus)
                {
                    case MIDI_SYSEX:
                        self.status = @"System Exclusive";
                        break;
                    case MIDI_TCQF:
                        self.status = @"MTC Quarter Frame";
                        self.data1 = [NSString stringWithFormat:@"%3d",
                                      eData1];
                        break;
                    case MIDI_SONG_POS:
                        self.status = @"Song Position";
                        self.data1 = [NSString stringWithFormat:
                                      @"Song Position %d     ",
                                      (eData1 + (256 * eData2))];
                        break;
                    case MIDI_SONG_SELECT:
                        self.status = @"Song Select";
                        self.data1 = [NSString stringWithFormat:@"%d",
                                      eData1];
                        break;
                    case MIDI_TUNE_REQ:
                        self.status = @"Tune Request";
                        break;
                    case MIDI_EOX:
                        self.status = @"End of SYSEX";
                        break;
                    case MIDI_CLOCK:
                        self.status = @"MIDI Clock";
                        break;
                    case MIDI_SEQ_START:
                        self.status = @"Sequencer Start";
                        break;
                    case MIDI_SEQ_CONTINUE:
                        self.status = @"Sequencer Continue";
                        break;
                    case MIDI_SEQ_STOP:
                        self.status = @"Sequencer Stop";
                        break;
                    case MIDI_ACTIVE_SENSE:
                        self.status = @"Active Sensing";
                        break;
                }
                
                break;
            default:
                break;
        }

        if (hexLength == 2)
        {
            self.hex = [NSString stringWithFormat:@" 0x%02X  0x%02X",
                        eStatus, eData1];
        }
        else if (hexLength == 3)
        {
            self.hex = [NSString stringWithFormat:@" 0x%02X  0x%02X  0x%02X",
                        eStatus, eData1, eData2];
        }
        else
        {
            self.hex = @"";
        }

    }

    return self;
}

- (id)copyWithZone:(NSZone *)zone
{
    LTViewerEvent *event = [[[self class] allocWithZone:zone] init];
    
    event.channel = [self.channel copyWithZone:zone];
    event.status = [self.status copyWithZone:zone];
    event.data1 = [self.data1 copyWithZone:zone];
    event.data2 = [self.data2 copyWithZone:zone];
    event.length = [self.length copyWithZone:zone];
    event.hex = [self.hex copyWithZone:zone];

    return event;
}

@end
