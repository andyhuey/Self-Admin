//
//  SelfAdminAppDelegate.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "SelfAdminAppDelegate.h"
#import "TrialController.h"

@implementation SelfAdminAppDelegate

- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app {
	return YES;
}

// Closing the last window (the setup window before a session, or the trial
// window afterwards) quits, rather than leaving the app running with none.
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
	return YES;
}

// Quitting mid-session asks first; if the operator goes ahead, the session
// ends early and the results so far are saved.
- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)sender {
	if (!self.trialCtrl.isSessionRunning) {
		return NSTerminateNow;
	}
	NSAlert *alert = [[NSAlert alloc] init];
	alert.alertStyle = NSAlertStyleWarning;
	alert.messageText = @"A session is in progress.";
	alert.informativeText = @"Quitting now ends the session early. The results so far will be saved, "
							"and the report will say the session was stopped early.";
	[alert addButtonWithTitle:@"Continue Session"];
	[alert addButtonWithTitle:@"End Session and Quit"];
	if ([alert runModal] != NSAlertSecondButtonReturn) {
		return NSTerminateCancel;
	}
	[self.trialCtrl stopSession];
	return NSTerminateNow;
}

@end
