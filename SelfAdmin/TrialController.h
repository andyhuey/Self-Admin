//
//  TrialController.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class SelfAdminModel;

@interface TrialController : NSObject {
	SelfAdminModel *saModel;
	
	IBOutlet NSWindow *trialWindow;
	
	IBOutlet NSImageView *drugImageView;
	IBOutlet NSImageView *moneyImageView;
	
	IBOutlet NSButton *beginButton;
	IBOutlet NSButton *drugButton;
	IBOutlet NSButton *moneyButton;
	
	IBOutlet NSTextField *instructionFld;
	IBOutlet NSTextField *timeRemFld;
	
	NSDate *sessionStartTime;
	NSDate *sessionTimeoutTime;
}

-(SelfAdminModel *) saModel;
-(void) setSaModel:(SelfAdminModel *) saModel;

-(void) showTrialWindow;

-(IBAction) beginButtonPressed:(id)sender;
-(IBAction) drugButtonPressed:(id)sender;
-(IBAction) moneyButtonPressed:(id)sender;

@end
