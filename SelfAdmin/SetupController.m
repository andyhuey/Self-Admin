//
//  SetupController.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "SetupController.h"
#import "SelfAdminModel.h"
#import "TrialData.h"
#import "Constants.h"

@implementation SetupController

/* -(SelfAdminModel *) saModel {
	return saModel;
}

-(void) setSaModel:(SelfAdminModel *) newSaModel {
	if (saModel != newSaModel) {
		[newSaModel retain];
		[saModel release];
		saModel = newSaModel;
	}
}
 */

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
	
-(void)prTableSingleClick:(id)sender {
	// edit value on single-click
	int rowIndex = [sender selectedRow];
	//NSLog(@"Editing row %d", rowIndex);
	if (rowIndex >= 0) {
		[sender editColumn:1 row:rowIndex withEvent:nil select:YES];
	}
}
	
-(IBAction) nextButtonPressed:(id)sender {
	// validate input fields
	// (also enforced by Number Formatters.)
	int nTrials = [numberOfTrialsField intValue];
	if (nTrials < 1 || nTrials > MaxNumOfTrials)
		return;
	int nSessionLength = [sessionLengthField intValue];
	if (nSessionLength < 1 || nSessionLength > MaxSessionLength)
		return;
	// must have a subject ID
	if ([[subjectIDField stringValue] length] < 1)
		return;
	
	// save to model
	saModel.label1 = [label1Field stringValue];
	saModel.label2 = [label2Field stringValue];
	saModel.subjectID = [subjectIDField stringValue];
	saModel.sessionLength = nSessionLength;
	saModel.numberOfTrials = nTrials;
	
	// init the array for the PR values
	[saModel initTrialList];
	/*aPrValues = [[NSMutableArray alloc] initWithCapacity:nTrials];
	for (int i=0; i < nTrials; i++) {
		[aPrValues addObject:@""];
	}*/
	
	// populate PR list	
	[prTableView reloadData];
	// set up click handling
	[prTableView setTarget:self];
	[prTableView setAction:@selector(prTableSingleClick:)];
	
	// enable PR list and OK button
	[self toggleProgRatioList:YES];
	
	// disable other fields
	[self toggleSetupFields:NO]; 
}

-(IBAction) okButtonPressed:(id)sender {
	// make sure we save the last cell
	[setupWindow makeFirstResponder:setupWindow];
	
	// validate PR values, and show warning if not progressive.
	if (![saModel isPrArrayProgressive]) {
		if ([self showNonProgressiveWarning] == NO) {
			return;
		}
	}
	
	// save values to model.
	// pass copy of model object along to TrialController.
	// close this window & show the trial window.
	// (the trial controller (or model) should actually be showing the trial window...)
	[setupWindow orderOut:self];
	[trialWindow makeKeyAndOrderFront: self];
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)aTableView {
	if (!aTableView) return 0;
	//int nTrials = [numberOfTrialsField intValue];
	return MAX(0, saModel.numberOfTrials);
}

- (id)			tableView:(NSTableView *)aTableView 
objectValueForTableColumn:(NSTableColumn *)aTableColumn 
			   row:(NSInteger)rowIndex {
	// first col is just row index. 2nd is data.
	if (aTableColumn == trialNumCol) {
		return [NSString stringWithFormat:@"%d", rowIndex+1];
	} else if (aTableColumn == prValCol) {
		//return [aPrValues objectAtIndex: rowIndex];
		TrialData *td = [saModel.trialList objectAtIndex: rowIndex];
		NSInteger prv = td.prValue;
		//NSLog(@"GET td.prValue= %d", prv);
		if (prv == -1) {
			return nil;
		} else {
			return [NSNumber numberWithInt: prv];
			//return [NSString stringWithFormat:@"%d", prv];
		}
	} else {
		return nil;
	}
}

-(void)tableView:(NSTableView *)aTableView 
  setObjectValue:(id)aData
  forTableColumn:(NSTableColumn *)aTableColumn
			 row:(NSInteger)rowIndex {
	if (aTableColumn == prValCol) {
		TrialData *td = [saModel.trialList objectAtIndex: rowIndex];
		NSInteger oldPrv = td.prValue;
		NSInteger newPrv = [aData intValue];
		if (oldPrv != newPrv) {
			// update the data source.
			td.prValue = newPrv;	// * not sure if this really works...
			//NSLog(@"SET td.prValue= %d", newPrv);
			//[aPrValues replaceObjectAtIndex:rowIndex withObject:aData];
			// select and edit the next row
			if (rowIndex < [saModel.trialList count] - 1) {
				[aTableView editColumn:1 row:rowIndex+1 withEvent:nil select:YES];
			}
		}
	}
}	

-(void) awakeFromNib {
	NSLog(@"wakey wakey!");
	// not sure if I'm doing this right...
	saModel = [[SelfAdminModel alloc] init];
	
	// set default values for setup fields.
	[subjectIDField setStringValue: DefaultSubjectID];
	[sessionLengthField setIntValue: DefaultSessionLength];
	[sessionLengthStepper setIntValue: DefaultSessionLength];
	[numberOfTrialsField setIntValue: DefaultNumOfTrials];
	[numberOfTrialsStepper setIntValue: DefaultNumOfTrials];

}

-(void) dealloc {
	[saModel release];
	saModel = nil;
	//[aPrValues release];
	//aPrValues = nil;
	[super dealloc];
}
@end
