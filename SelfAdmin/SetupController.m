//
//  SetupController.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "SetupController.h"
#import "SelfAdminModel.h"

@implementation SetupController

-(SelfAdminModel *) saModel {
	return saModel;
}

-(void) setSaModel:(SelfAdminModel *) newSaModel {
	if (saModel != newSaModel) {
		[newSaModel retain];
		[saModel release];
		saModel = newSaModel;
	}
}

- (IBAction) sessionLengthValueChanged:(id)sender {
	int myValue = [sender intValue];
	//NSLog(@"myValue = %d ", myValue);
	[sessionLengthField setIntValue: myValue];
	[sessionLengthStepper setIntValue: myValue];
	//NSLog(@"sessionLengthStepper = %d", [sessionLengthStepper intValue]);
}

- (IBAction) numberOfTrialsValueChanged:(id)sender {
	int myValue = [sender intValue];
	[numberOfTrialsField setIntValue: myValue];
	[numberOfTrialsStepper setIntValue: myValue];
}

-(IBAction) cancelButtonPressed:(id)sender {
	// close the window and the app.
	// http://bit.ly/hQmPpR -- could just hook this up in IB.
	[NSApp terminate: nil];
}

-(void) toggleSetupFields: (BOOL) enable {
	[label1Field setEnabled: enable];
	[label2Field setEnabled: enable];
	[subjectIDField setEnabled: enable];
	[sessionLengthField setEnabled: enable];
	[numberOfTrialsField setEnabled: enable];
	[sessionLengthStepper setEnabled: enable];
	[numberOfTrialsStepper setEnabled: enable];
	
	[nextButton setEnabled: enable];
}

-(void) toggleProgRatioList: (BOOL) enable {
	[prTableView setEnabled: enable];
	[okButton setEnabled: enable];
}

-(BOOL) showNonProgressiveWarning {
	// return true to continue, false to go back
	int iResponse = 
	NSRunAlertPanel(@"Warning", 
					@"Non-increasing progressive ratio detected.",
					@"Continue", @"Cancel", /*ThirdButtonHere:*/nil
					/*, args for a printf-style msg go here */);
	switch(iResponse) {
		case NSAlertDefaultReturn:    /* user pressed Continue */
			return YES;
			break;
		case NSAlertAlternateReturn:  /* user pressed Cancel */
			break;
		case NSAlertOtherReturn:      /* user pressed the third button */
			break;
		case NSAlertErrorReturn:      /* an error occurred */
			break;
	}
	return NO;
}
	
-(IBAction) nextButtonPressed:(id)sender {
	// validate input fields
	
	// populate PR list	
	
	// enable PR list and OK button
	[self toggleProgRatioList:YES];
	
	// disable other fields
	[self toggleSetupFields:NO]; 
}

-(IBAction) okButtonPressed:(id)sender {
	// validate PR values
	
	// show warning if not progressive.
	if ([self showNonProgressiveWarning] == NO) {
		return;
	}
	
	// set up & open trial window, and close this one...
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)aTableView {
	// TODO: return 0, maybe, before 'next' is hit.
	// then, return value from # of trials box.
	return 100;
}

- (id)			tableView:(NSTableView *)aTableView 
objectValueForTableColumn:(NSTableColumn *)aTableColumn 
			   row:(NSInteger)rowIndex {
	// TODO: much to do here...
	return [NSString stringWithFormat:@"Row = %d", rowIndex];
}


-(void) awakeFromNib {
	//NSLog(@"wakey wakey!");
	// not sure if I'm doing this right...
	self.saModel = [[SelfAdminModel new] autorelease];
}

// not sure if I need this...
-(void) dealloc {
	// set stuff to nil...
	self.saModel = nil;	//?
	[super dealloc];
}
@end
