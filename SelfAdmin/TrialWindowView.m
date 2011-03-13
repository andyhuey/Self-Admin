//
//  TrialWindowView.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/13/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "TrialWindowView.h"
#import "TrialController.h"

@implementation TrialWindowView

/*-(BOOL)acceptsFirstMouse:(NSEvent *)theEvent {
	return YES;
}*/

- (void)mouseDown:(NSEvent *)theEvent {
	NSLog(@"received mousedown");
	[trialCtrl handleMouseClick];
}

- (id)initWithFrame:(NSRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
    }
    return self;
}

- (void)drawRect:(NSRect)dirtyRect {
    // Drawing code here.
}

@end
