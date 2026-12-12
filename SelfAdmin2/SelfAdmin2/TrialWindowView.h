//
//  TrialWindowView.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class TrialController;

// Content view of the trial window: forwards every mouse click to the controller.
@interface TrialWindowView : NSView

@property (nonatomic, weak) IBOutlet TrialController *trialCtrl;

@end
