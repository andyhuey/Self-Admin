//
//  TrialWindowView.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/13/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class TrialController;

@interface TrialWindowView : NSView {
	IBOutlet TrialController *trialCtrl;
}

@end
