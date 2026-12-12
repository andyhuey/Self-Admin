//
//  TrialController.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class SelfAdminModel;

// Runs the trial window: the session timer, the choices and the click counting.
@interface TrialController : NSObject

@property (nonatomic, strong) SelfAdminModel *saModel;

-(void) showTrialWindow;
-(void) handleMouseClick;

-(IBAction) beginButtonPressed:(id)sender;
-(IBAction) drugButtonPressed:(id)sender;
-(IBAction) moneyButtonPressed:(id)sender;

@end
