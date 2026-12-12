//
//  SelfAdminAppDelegate.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class SetupController;
@class TrialController;

@interface SelfAdminAppDelegate : NSObject <NSApplicationDelegate>

@property (nonatomic, strong) IBOutlet NSWindow *window;
@property (nonatomic, weak) IBOutlet SetupController *setupCtrl;
@property (nonatomic, weak) IBOutlet TrialController *trialCtrl;

@end
