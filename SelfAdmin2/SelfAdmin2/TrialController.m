//
//  TrialController.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//
//  The trial window. Passes the subject's input and a once-a-second tick to
//  the SessionEngine and shows whatever state the engine is in; at the end,
//  saves the report and opens it.
//

#import "TrialController.h"
#import "Constants.h"
#import "SelfAdminModel.h"
#import "SessionEngine.h"
#import "ReportWriter.h"
#import "ResultsStore.h"
#import "TrialWindowView.h"

@interface TrialController () <SessionEngineDelegate, NSWindowDelegate>

@property (nonatomic, strong) IBOutlet NSWindow *trialWindow;
@property (nonatomic, weak) IBOutlet TrialWindowView *trWinView;

@property (nonatomic, weak) IBOutlet NSImageView *drugImageView;
@property (nonatomic, weak) IBOutlet NSImageView *moneyImageView;

@property (nonatomic, weak) IBOutlet NSButton *beginButton;
@property (nonatomic, weak) IBOutlet NSButton *drugButton;
@property (nonatomic, weak) IBOutlet NSButton *moneyButton;

@property (nonatomic, weak) IBOutlet NSTextField *instructionFld;
@property (nonatomic, weak) IBOutlet NSTextField *timeRemFld;
@property (nonatomic, weak) IBOutlet NSTextField *clickCountFld;
@property (nonatomic, weak) IBOutlet NSTextField *trialNoFld;

@property (nonatomic, strong) SessionEngine *engine;

@end

@implementation TrialController {
	NSTimer *sessionTimer;
}

-(void) awakeFromNib {
	[self showBeginScreen:YES];
	self.trialWindow.delegate = self;
}

-(BOOL) isSessionRunning {
	return self.engine.isRunning;
}

-(void) stopSession {
	[self.engine stop];
}

// The subject can't close the window (close button or Command-W) mid-session.
-(BOOL) windowShouldClose:(NSWindow *)sender {
	return !self.isSessionRunning;
}

-(void) dealloc {
	[sessionTimer invalidate];
}

-(void) showTrialWindow {
	// this should be called from the setup controller,
	// to pass control to the trial controller.
	[self.trialWindow makeKeyAndOrderFront: self];

	[self.drugButton setTitle: self.saModel.label1];
	[self.moneyButton setTitle: self.saModel.label2];
	[self.drugButton sizeToFit];
	[self.moneyButton sizeToFit];
	[self.trialNoFld setHidden:YES];
}

// -- input

-(IBAction) beginButtonPressed:(id)sender {
	if (self.engine != nil) {
		return;
	}
	self.engine = [[SessionEngine alloc] initWithModel:self.saModel];
	self.engine.delegate = self;

	[self showBeginScreen:NO];
	sessionTimer = [NSTimer scheduledTimerWithTimeInterval: 1
													target: self
												  selector: @selector(sessionTimerFired:)
												  userInfo: nil
												   repeats: YES];
	[self.engine start];
}

-(IBAction) drugButtonPressed:(id)sender {
	[self.engine choose:SAOptionDrug];
}

-(IBAction) moneyButtonPressed:(id)sender {
	[self.engine choose:SAOptionMoney];
}

-(void) handleMouseClick {
	[self.engine click];
}

-(void) sessionTimerFired:(NSTimer *)timer {
	[self.engine tick];
	if (self.engine.isRunning) {
		// update the countdown
		NSInteger totSeconds = (NSInteger)self.engine.timeRemaining;
		self.timeRemFld.stringValue =
			[NSString stringWithFormat: TimeRemMsg, (long)(totSeconds / 60), (long)(totSeconds % 60)];
	}
}

// -- SessionEngineDelegate

-(void) sessionEngineDidCountClick:(SessionEngine *)engine {
	NSBeep();
	[self updateClickCount];
}

-(void) sessionEngineDidChangeState:(SessionEngine *)engine {
	switch (engine.state) {
		case SASessionStateNotStarted:
			break;
		case SASessionStateChoosing:
			[self showChoiceScreen];
			break;
		case SASessionStateResponding:
			[self showResponseScreen];
			break;
		case SASessionStateFinished:
			[self finishSession];
			break;
	}
}

// -- screens

-(void)showBeginScreen:(BOOL)isBegin {
	// we only see this screen once, when we first start the process
	[self.beginButton setHidden: !isBegin];

	[self.drugImageView setHidden:isBegin];
	[self.moneyImageView setHidden:isBegin];
	[self.drugButton setHidden:isBegin];
	[self.moneyButton setHidden:isBegin];
	[self.instructionFld setHidden:isBegin];
	[self.timeRemFld setHidden:isBegin];

	[self.trialNoFld setHidden:YES];
	[self.clickCountFld setHidden:YES];
}

-(void) showImageForOption:(SAOption)option index:(NSInteger)index inView:(NSImageView *)view {
	NSString *path = [self.saModel imagePathForOption:option index:index];
	view.image = path ? [[NSImage alloc] initWithContentsOfFile:path] : nil;
}

-(void) showChoiceScreen {
	[self showBeginScreen:NO];

	self.instructionFld.stringValue =
		[NSString stringWithFormat: ChoiceInstructionMsg, self.saModel.label1, self.saModel.label2];

	// each image moves on one step every time its option is chosen
	[self showImageForOption:SAOptionDrug
					   index:[self.engine choicesMadeForOption:SAOptionDrug]
					  inView:self.drugImageView];
	[self showImageForOption:SAOptionMoney
					   index:[self.engine choicesMadeForOption:SAOptionMoney]
					  inView:self.moneyImageView];
}

-(void) showResponseScreen {
	// hide the pictures and buttons
	[self.drugImageView setHidden:YES];
	[self.moneyImageView setHidden:YES];
	[self.drugButton setHidden:YES];
	[self.moneyButton setHidden:YES];

	// show the trial # and instructions
	[self.trialNoFld setHidden:NO];
	self.trialNoFld.stringValue =
		[NSString stringWithFormat:@"Trial # %ld", (long)(self.engine.currentTrialIndex + 1)];

	NSString *label = (self.engine.currentOption == SAOptionDrug) ? self.saModel.label1 : self.saModel.label2;
	self.instructionFld.stringValue = [NSString stringWithFormat: TrialInstructionMsg, label];

	[self updateClickCount];
	[self.clickCountFld setHidden: self.saModel.clickCounter == SAClickCounterNone];
}

// "Clicks: 3" or "Clicks: 3 of 30", per the setup option.
-(void) updateClickCount {
	if (self.saModel.clickCounter == SAClickCounterCountAndTarget) {
		self.clickCountFld.stringValue = [NSString stringWithFormat: ClickCountAndTargetMsg,
			(long)self.engine.clickCount, (long)self.engine.targetClicks];
	} else {
		self.clickCountFld.stringValue = [NSString stringWithFormat: ClickCountMsg,
			(long)self.engine.clickCount];
	}
}

-(void) finishSession {
	[sessionTimer invalidate];
	sessionTimer = nil;

	// the engine ignores the choice buttons now, so don't show them
	[self.drugButton setHidden:YES];
	[self.moneyButton setHidden:YES];
	[self.trialNoFld setHidden:YES];
	[self.clickCountFld setHidden:YES];

	NSString *instFldVal;
	switch (self.engine.endReason) {
		case SASessionEndReasonTimedOut:	instFldVal = @"Session timed out."; break;
		case SASessionEndReasonStopped:		instFldVal = @"Session stopped early."; break;
		default:							instFldVal = @"Session complete."; break;
	}
	NSString *fileName = [self saveResults];
	if (fileName != nil) {
		self.instructionFld.stringValue =
			[NSString stringWithFormat:@"%@\nData written to %@", instFldVal, fileName];
	} else {
		self.instructionFld.stringValue =
			[NSString stringWithFormat:@"%@\nResults were NOT saved.", instFldVal];
	}

	// show the final images: one step per choice earned (completed trial),
	// the same way the images advance during the session
	[self showImageForOption:SAOptionDrug
					   index:[self.saModel choicesEarnedForOption:SAOptionDrug]
					  inView:self.drugImageView];
	[self.drugImageView setHidden:NO];
	[self showImageForOption:SAOptionMoney
					   index:[self.saModel choicesEarnedForOption:SAOptionMoney]
					  inView:self.moneyImageView];
	[self.moneyImageView setHidden:NO];

	// open the results file in the default app for text files
	if (fileName != nil) {
		[[NSWorkspace sharedWorkspace] openURL: [NSURL fileURLWithPath: fileName]];
	}
}

// -- saving

// Writes the report and CSV to the results folder. Returns the report's
// path, or nil if it couldn't be saved anywhere.
-(NSString *) saveResults {
	NSString *report = [ReportWriter reportForModel:self.saModel];
	NSString *csv = [ReportWriter csvForModel:self.saModel];

	NSURL *folder = self.saModel.resultsFolder ?: [ResultsStore defaultFolderURL];
	NSError *error = nil;
	NSString *path = nil;
	if ([ResultsStore prepareFolder:folder error:&error]) {
		NSString *baseName = [ResultsStore baseNameForSubjectID:self.saModel.subjectID
													  startTime:self.saModel.sessionStartTime];
		path = [ResultsStore writeReport:report csv:csv toFolder:folder baseName:baseName error:&error];
	}
	if (path == nil) {
		path = [self saveReport:report csv:csv afterError:error];
	}
	return path;
}

// The results couldn't be written: say why and let the operator pick
// another place (the CSV goes next to the chosen report file), until it's saved or they choose not to save.
// Returns the path written, or nil if they gave up.
-(NSString *) saveReport:(NSString *)report csv:(NSString *)csv afterError:(NSError *)error {
	while (YES) {
		NSAlert *alert = [[NSAlert alloc] init];
		alert.alertStyle = NSAlertStyleCritical;
		alert.messageText = @"The results file couldn't be saved.";
		alert.informativeText = [NSString stringWithFormat:
			@"%@\n\nChoose another location, or the results from this session will be lost.",
			error.localizedDescription];
		[alert addButtonWithTitle:@"Save As…"];
		[alert addButtonWithTitle:@"Don't Save"];
		if ([alert runModal] != NSAlertFirstButtonReturn) {
			return nil;
		}

		NSSavePanel *panel = [NSSavePanel savePanel];
		panel.nameFieldStringValue = [ResultsStore fileNameForSubjectID:self.saModel.subjectID
															  startTime:self.saModel.sessionStartTime];
		if ([panel runModal] != NSModalResponseOK) {
			continue;	// back to the alert
		}
		NSString *path = panel.URL.path;
		NSError *saveError = nil;
		if ([ResultsStore writeReport:report csv:csv toPath:path error:&saveError]) {
			return path;
		}
		error = saveError;
	}
}

@end
