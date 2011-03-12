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
	
-(void)prTableSingleClick:(id)sender {
	int rowIndex = [sender selectedRow];	// or clickedRow?
	//NSLog(@"Editing row %d", rowIndex);
	if (rowIndex >= 0) {
		[sender editColumn:1 row:rowIndex withEvent:nil select:YES];
	}
}
	
-(IBAction) nextButtonPressed:(id)sender {
	// validate input fields
	// (these are enforced by Number Formatters, so I shouldn't really need to check these.)
	int nTrials = [numberOfTrialsField intValue];
	if (nTrials < 1 || nTrials > 100)
		return;
	int nSessionLength = [sessionLengthField intValue];
	if (nSessionLength < 1 || nSessionLength > 99999)
		return;
	
	// init the array for the PR values
	aPrValues = [[NSMutableArray alloc] initWithCapacity:nTrials];
	for (int i=0; i < nTrials; i++) {
		[aPrValues addObject:@""];
	}
	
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

-(BOOL) isPrArrayProgressive {
	// returns true if array is progressive
	int iPrevVal = 0;
	for (int i=0; i< [aPrValues count]; i++) {
		int iCurrVal = [[aPrValues objectAtIndex: i] intValue];
		//NSLog(@"iCurrVal = %d", iCurrVal);
		if (iCurrVal <= iPrevVal) {
			return NO;
		}
		iPrevVal = iCurrVal;
	}
	return YES;
}

-(IBAction) okButtonPressed:(id)sender {
	// make sure we save the last cell
	[setupWindow makeFirstResponder:setupWindow];	// ??
	
	// validate PR values, and how warning if not progressive.
	if (![self isPrArrayProgressive]) {
		if ([self showNonProgressiveWarning] == NO) {
			return;
		}
	}
	
	// save values to model.
	// pass pointer to (or copy of) model object along to TrialController.
	// close this window & show the trial window.
	// (the trial controller should actually be showing the trial window...)
	[setupWindow orderOut:self];
	[trialWindow makeKeyAndOrderFront: self];
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)aTableView {
	if (!aTableView) return 0;
	// TODO: return 0, maybe, before 'next' is hit.
	// then, return value from # of trials box.
	int nTrials = [numberOfTrialsField intValue];
	return MAX(0, nTrials);
	//return 100;
}

- (id)			tableView:(NSTableView *)aTableView 
objectValueForTableColumn:(NSTableColumn *)aTableColumn 
			   row:(NSInteger)rowIndex {
	// first col is just row index. 2nd is data.
	if (aTableColumn == trialNumCol) {
		return [NSString stringWithFormat:@"%d", rowIndex+1];
	} else if (aTableColumn == prValCol) {
		return [aPrValues objectAtIndex: rowIndex];
	} else {
		return nil;
	}
}

-(void)tableView:(NSTableView *)aTableView 
  setObjectValue:(id)aData
  forTableColumn:(NSTableColumn *)aTableColumn
			 row:(NSInteger)rowIndex {
	if (aTableColumn == prValCol) {
		NSString *oldData;
		oldData = [aPrValues objectAtIndex: rowIndex];
		if (![oldData isEqual: aData]) {
			// update the data source.
			[aPrValues replaceObjectAtIndex:rowIndex withObject:aData];
			// * I wonder if I can select the next row here...
			if (rowIndex < [aPrValues count] - 1) {
				//[aTableView selectRowIndexes:[NSIndexSet indexSetWithIndex:rowIndex+1] byExtendingSelection:NO];
				[aTableView editColumn:1 row:rowIndex+1 withEvent:nil select:YES];
			}
		}
	}
}	

-(void) awakeFromNib {
	//NSLog(@"wakey wakey!");
	// not sure if I'm doing this right...
	self.saModel = [[SelfAdminModel new] autorelease];
}

// not sure if I need this...
-(void) dealloc {
	// set stuff to nil...
	[self.saModel release];
	self.saModel = nil;
	[aPrValues release];
	aPrValues = nil;
	[super dealloc];
}
@end
