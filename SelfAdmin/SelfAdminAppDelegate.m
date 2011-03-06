//
//  SelfAdminAppDelegate.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/5/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "SelfAdminAppDelegate.h"

@implementation SelfAdminAppDelegate

//@synthesize window;

-(SetupController *) setupCtrl {
	return setupCtrl;
}

-(void) setSetupCtrl:(SetupController *) newSetupCtrl {
	if (setupCtrl != newSetupCtrl) {
		[newSetupCtrl retain];
		[setupCtrl release];
		setupCtrl = newSetupCtrl;
	}
}

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
	// Insert code here to initialize your application 
}

@end
