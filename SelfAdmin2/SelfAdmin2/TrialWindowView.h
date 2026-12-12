//
//  TrialWindowView.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/13/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class TrialController;

// Content view of the trial window: forwards every mouse click to the controller.
@interface TrialWindowView : NSView

@property (nonatomic, weak) IBOutlet TrialController *trialCtrl;

@end
