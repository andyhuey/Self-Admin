//
//  SelfAdminModel.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>


@interface SelfAdminModel : NSObject {
	//setup variables
	NSString *label1;	// drug
	NSString *label2;	// money
	NSString *subjectID;
	NSInteger *sessionLength;
	NSInteger *numberOfTrials;
	
}
// getters and setters
-(NSString *) label1;
-(void) setLabel1:(NSString *) label1;
-(NSString *) label2;
-(void) setLabel2:(NSString *) label2;
-(NSString *) subjectID;
-(void) setSubjectID:(NSString *) subjectID;


@end
