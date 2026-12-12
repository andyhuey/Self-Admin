//
//  PrintView.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import <Cocoa/Cocoa.h>

// Used only to print the results report.
@interface PrintView : NSDocument

-(void) printResults: (NSString *) rptData;

@end
