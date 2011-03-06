//
//  SelfAdminAppDelegate.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/5/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@interface SelfAdminAppDelegate : NSObject <NSApplicationDelegate> {
    NSWindow *window;
}

@property (assign) IBOutlet NSWindow *window;

@end
