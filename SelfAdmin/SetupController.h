//
//  SetupController.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class SelfAdminModel;

@interface SetupController : NSObject {
	SelfAdminModel *saModel;
	
	IBOutlet NSWindow *setupWindow;
	IBOutlet NSWindow *trialWindow;
	
	IBOutlet NSTextField *label1Field;	// drug
	IBOutlet NSTextField *label2Field;	// money
	IBOutlet NSTextField *subjectIDField;
	IBOutlet NSTextField *sessionLengthField;
	IBOutlet NSTextField *numberOfTrialsField;
	IBOutlet NSStepper *sessionLengthStepper;
	IBOutlet NSStepper *numberOfTrialsStepper;
	
	IBOutlet NSButton *cancelButton;
	IBOutlet NSButton *nextButton;
	IBOutlet NSButton *okButton;
	
	IBOutlet NSTableView *prTableView;
	IBOutlet NSTableColumn *trialNumCol;
	IBOutlet NSTableColumn *prValCol;
	
	//NSMutableArray *aPrValues;
}

//-(SelfAdminModel *) saModel;
//-(void) setSaModel:(SelfAdminModel *) saModel;

-(IBAction) sessionLengthValueChanged:(id)sender;
-(IBAction) numberOfTrialsValueChanged:(id)sender;

-(IBAction) cancelButtonPressed:(id)sender;
-(IBAction) nextButtonPressed:(id)sender;
-(IBAction) okButtonPressed:(id)sender;

@end
