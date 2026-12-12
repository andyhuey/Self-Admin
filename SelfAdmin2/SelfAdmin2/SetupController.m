//
//  SetupController.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "SetupController.h"
#import "TrialController.h"
#import "SelfAdminModel.h"
#import "TrialData.h"
#import "Constants.h"
#import "PRSchedule.h"
#import "ResultsStore.h"

static NSString * const LastClickCounterKey = @"LastClickCounter";

@interface SetupController ()

@property (nonatomic, strong) SelfAdminModel *saModel;

@property (nonatomic, weak) IBOutlet TrialController *trialCtrl;
@property (nonatomic, strong) IBOutlet NSWindow *setupWindow;

@property (nonatomic, weak) IBOutlet NSTextField *label1Field;	// drug
@property (nonatomic, weak) IBOutlet NSTextField *label2Field;	// money
@property (nonatomic, weak) IBOutlet NSTextField *subjectIDField;
@property (nonatomic, weak) IBOutlet NSTextField *sessionLengthField;
@property (nonatomic, weak) IBOutlet NSTextField *numberOfTrialsField;
@property (nonatomic, weak) IBOutlet NSStepper *sessionLengthStepper;
@property (nonatomic, weak) IBOutlet NSStepper *numberOfTrialsStepper;
@property (nonatomic, weak) IBOutlet NSPopUpButton *clickCounterPopup;
@property (nonatomic, weak) IBOutlet NSTextField *resultsFolderField;
@property (nonatomic, copy) NSURL *resultsFolder;

@property (nonatomic, weak) IBOutlet NSButton *cancelButton;
@property (nonatomic, weak) IBOutlet NSButton *nextButton;
@property (nonatomic, weak) IBOutlet NSButton *okButton;

@property (nonatomic, weak) IBOutlet NSTableView *prTableView;
@property (nonatomic, weak) IBOutlet NSTableColumn *trialNumCol;
@property (nonatomic, weak) IBOutlet NSTableColumn *prValCol;

@end

@implementation SetupController

-(void) awakeFromNib {
	self.saModel = [[SelfAdminModel alloc] init];

	// disable PR list and OK button
	[self toggleProgRatioList:NO];

	// set default values for setup fields.
	[self.subjectIDField setStringValue: DefaultSubjectID];
	[self.sessionLengthField setIntegerValue: DefaultSessionLength];
	[self.sessionLengthStepper setIntegerValue: DefaultSessionLength];
	[self.numberOfTrialsField setIntegerValue: DefaultNumOfTrials];
	[self.numberOfTrialsStepper setIntegerValue: DefaultNumOfTrials];

	// click counter: the last setting used, or Count
	SAClickCounter counter = DefaultClickCounter;
	id saved = [[NSUserDefaults standardUserDefaults] objectForKey:LastClickCounterKey];
	if ([saved isKindOfClass:[NSNumber class]]
		&& [self.clickCounterPopup.menu itemWithTag:[saved integerValue]] != nil) {
		counter = [saved integerValue];
	}
	[self.clickCounterPopup selectItemWithTag:counter];

	// results folder: the one chosen last time, or ~/Documents/SelfAdmin Results
	self.resultsFolder = [ResultsStore folderURLInDefaults:[NSUserDefaults standardUserDefaults]];
}

-(void) setResultsFolder:(NSURL *)folder {
	_resultsFolder = [folder copy];
	NSString *path = folder.path;
	self.resultsFolderField.stringValue = [path stringByAbbreviatingWithTildeInPath] ?: @"";
	self.resultsFolderField.toolTip = path;
}

-(IBAction) chooseResultsFolder:(id)sender {
	NSOpenPanel *panel = [NSOpenPanel openPanel];
	panel.canChooseDirectories = YES;
	panel.canChooseFiles = NO;
	panel.canCreateDirectories = YES;
	panel.allowsMultipleSelection = NO;
	panel.prompt = @"Choose";
	panel.message = @"Choose the folder for results files.";
	panel.directoryURL = self.resultsFolder;
	[panel beginSheetModalForWindow:self.setupWindow completionHandler:^(NSModalResponse result) {
		if (result == NSModalResponseOK && panel.URL != nil) {
			self.resultsFolder = panel.URL;
			// remembered right away, even if this session never starts
			[ResultsStore saveFolderURL:panel.URL toDefaults:[NSUserDefaults standardUserDefaults]];
		}
	}];
}

- (IBAction) sessionLengthValueChanged:(id)sender {
	NSInteger myValue = [sender integerValue];
	[self.sessionLengthField setIntegerValue: myValue];
	[self.sessionLengthStepper setIntegerValue: myValue];
}

- (IBAction) numberOfTrialsValueChanged:(id)sender {
	NSInteger myValue = [sender integerValue];
	[self.numberOfTrialsField setIntegerValue: myValue];
	[self.numberOfTrialsStepper setIntegerValue: myValue];
}

-(IBAction) cancelButtonPressed:(id)sender {
	// close the window and the app.
	[NSApp terminate: nil];
}

-(void) toggleSetupFields: (BOOL) enable {
	[self.label1Field setEnabled: enable];
	[self.label2Field setEnabled: enable];
	[self.subjectIDField setEnabled: enable];
	[self.sessionLengthField setEnabled: enable];
	[self.numberOfTrialsField setEnabled: enable];
	[self.sessionLengthStepper setEnabled: enable];
	[self.numberOfTrialsStepper setEnabled: enable];
	[self.clickCounterPopup setEnabled: enable];
	[self.nextButton setEnabled: enable];
}

-(void) toggleProgRatioList: (BOOL) enable {
	[self.prTableView setEnabled: enable];
	[self.okButton setEnabled: enable];
}

-(void) showInvalidDataWarning {
	NSAlert *alert = [[NSAlert alloc] init];
	alert.alertStyle = NSAlertStyleWarning;
	alert.messageText = @"Warning";
	alert.informativeText = @"Invalid or missing data in list.";
	[alert addButtonWithTitle:@"OK"];
	[alert runModal];
}

-(BOOL) showNonProgressiveWarning {
	// return true to continue, false to go back
	NSAlert *alert = [[NSAlert alloc] init];
	alert.alertStyle = NSAlertStyleWarning;
	alert.messageText = @"Warning";
	alert.informativeText = @"Non-increasing progressive ratio detected.";
	[alert addButtonWithTitle:@"Continue"];
	[alert addButtonWithTitle:@"Cancel"];
	return [alert runModal] == NSAlertFirstButtonReturn;
}

-(void)prTableSingleClick:(NSTableView *)sender {
	// edit value on single-click
	NSInteger rowIndex = [sender selectedRow];
	if (rowIndex >= 0) {
		[sender editColumn:1 row:rowIndex withEvent:nil select:YES];
	}
}

-(IBAction) nextButtonPressed:(id)sender {
	// validate input fields
	// (also enforced by Number Formatters.)
	NSInteger nTrials = [self.numberOfTrialsField integerValue];
	if (nTrials < 1 || nTrials > MaxNumOfTrials)
		return;
	NSInteger nSessionLength = [self.sessionLengthField integerValue];
	if (nSessionLength < 1 || nSessionLength > MaxSessionLength)
		return;
	// must have a subject ID
	if ([[self.subjectIDField stringValue] length] < 1)
		return;

	// save to model
	self.saModel.label1 = [self.label1Field stringValue];
	self.saModel.label2 = [self.label2Field stringValue];
	self.saModel.subjectID = [self.subjectIDField stringValue];
	self.saModel.sessionLength = nSessionLength;
	self.saModel.numberOfTrials = nTrials;
	self.saModel.clickCounter = self.clickCounterPopup.selectedTag;

	// init the array for the PR values: the list from the last session if
	// it has the same number of trials, otherwise the default schedule
	[self.saModel initTrialList];
	self.saModel.prValues = [PRSchedule initialValuesForCount:nTrials];

	// populate PR list
	[self.prTableView reloadData];
	// set up click handling
	[self.prTableView setTarget:self];
	[self.prTableView setAction:@selector(prTableSingleClick:)];

	// enable PR list and OK button
	[self toggleProgRatioList:YES];

	// disable other fields
	[self toggleSetupFields:NO];
}

-(IBAction) okButtonPressed:(id)sender {
	// make sure we save the last cell
	[self.setupWindow makeFirstResponder:self.setupWindow];

	// validate PR values, and show warning if not progressive.
	if (![self.saModel isPrArrayValid]) {
		[self showInvalidDataWarning];
		return;
	}
	if (![self.saModel isPrArrayProgressive]) {
		if ([self showNonProgressiveWarning] == NO) {
			return;
		}
	}

	// the results folder must be there before the subject starts
	NSError *folderError = nil;
	if (![ResultsStore prepareFolder:self.resultsFolder error:&folderError]) {
		NSAlert *alert = [[NSAlert alloc] init];
		alert.alertStyle = NSAlertStyleWarning;
		alert.messageText = @"The results folder isn't available.";
		alert.informativeText = folderError.localizedDescription ?: @"";
		[alert addButtonWithTitle:@"OK"];
		[alert runModal];
		return;
	}
	self.saModel.resultsFolder = self.resultsFolder;

	// start with this list next time
	[PRSchedule saveLastUsedValues:self.saModel.prValues];
	[[NSUserDefaults standardUserDefaults] setInteger:self.saModel.clickCounter forKey:LastClickCounterKey];

	// pass the model along to TrialController.
	self.trialCtrl.saModel = self.saModel;

	// close this window & show the trial window.
	[self.trialCtrl showTrialWindow];
	[self.setupWindow orderOut:self];
}

// -- NSTableViewDataSource

- (NSInteger)numberOfRowsInTableView:(NSTableView *)aTableView {
	if (!aTableView) return 0;
	return MAX(0, self.saModel.numberOfTrials);
}

- (id)			tableView:(NSTableView *)aTableView
objectValueForTableColumn:(NSTableColumn *)aTableColumn
					  row:(NSInteger)rowIndex {
	// first col is just row index. 2nd is data.
	if (aTableColumn == self.trialNumCol) {
		return [NSString stringWithFormat:@"%ld", (long)(rowIndex+1)];
	} else if (aTableColumn == self.prValCol) {
		NSInteger prv = self.saModel.trialList[rowIndex].prValue;
		if (prv == -1) {
			return nil;
		} else {
			return @(prv);
		}
	} else {
		return nil;
	}
}

-(void)tableView:(NSTableView *)aTableView
  setObjectValue:(id)aData
  forTableColumn:(NSTableColumn *)aTableColumn
			 row:(NSInteger)rowIndex {
	if (aTableColumn == self.prValCol) {
		TrialData *td = self.saModel.trialList[rowIndex];
		NSInteger newPrv = [aData integerValue];
		if (td.prValue != newPrv) {
			// update the data source.
			td.prValue = newPrv;
			// select and edit the next row
			if (rowIndex < (NSInteger)self.saModel.trialList.count - 1) {
				[aTableView editColumn:1 row:rowIndex+1 withEvent:nil select:YES];
			}
		}
	}
}

@end
