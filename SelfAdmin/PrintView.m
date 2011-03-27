//
//  PrintView.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/27/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "PrintView.h"

@implementation PrintView

NSAttributedString* asRptData;

- (NSView *)printableView
{
    NSTextView    *printView;
    NSDictionary    *titleAttr;	
    
    // CREATE THE PRINT VIEW
    // 480 pixels wide seems like a good width for printing text
    printView = [[[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 480, 200)] autorelease];
	// maybe - printView = [[[NSTextView alloc] initWithFrame:[[self printInfo] imageablePageBounds]] autorelease];
    [printView setVerticallyResizable:YES];
    [printView setHorizontallyResizable:NO];
	
    // ADD THE TEXT
    // This assumes there is an NSTextField called titleField
    // and an NSTextView called mainTextView
	
    [[printView textStorage] beginEditing];
	
    // Set the attributes for the title
    titleAttr = [NSDictionary dictionaryWithObject:
				 [NSFont boldSystemFontOfSize:14] forKey:NSFontAttributeName];
    
    // Add the title
    [[printView textStorage] appendAttributedString:[[[NSAttributedString alloc]
		initWithString:@"Self-Admin Test Results" attributes:titleAttr] autorelease]];
    
    // Create a couple returns between the title and the body
    [[printView textStorage] appendAttributedString:[[[NSAttributedString alloc] 
		initWithString:@"\n\n"] autorelease]];
    
    // Add the body text
    [[printView textStorage] appendAttributedString:asRptData ];
    
    // Center the title
    [printView setAlignment:NSCenterTextAlignment range:NSMakeRange(0, 
						[@"Self-Admin Test Results" length])];
    
    [[printView textStorage] endEditing];
    
    // Resize the print view to fit the added text
    // (Is this done automatically?)
    [printView sizeToFit];
    
    return printView;
}
-(void) printResults: (NSString *) rptData {
	// create an attributed string with fixed-width font
	NSFont *font = [NSFont fontWithName:@"Menlo-Regular" size:14.0];
	NSDictionary *attrsDictionary = 
	[NSDictionary dictionaryWithObject:font forKey:NSFontAttributeName];
	asRptData =	
    [[NSAttributedString alloc] initWithString:rptData attributes:attrsDictionary];
	
    NSPrintOperation *printOperation;
    
    // This will scale the view to fit the page without centering it.
    // It would be better to specify these default settings when
    // the document is created instead of in the print method.
    [[self printInfo] setHorizontalPagination:NSFitPagination];
    [[self printInfo] setHorizontallyCentered:NO];
    [[self printInfo] setVerticallyCentered:NO];
    
    // Setup the print operation with the print info and view
    printOperation = [NSPrintOperation printOperationWithView:[self printableView] printInfo:[self printInfo]];
    [printOperation runOperation];
	//[printOperation runOperationModalForWindow:[self window] delegate:nil
								//didRunSelector:NULL contextInfo:NULL];
	
}


/*- (id)initWithFrame:(NSRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
    }
    return self;
}*/

//- (void)drawRect:(NSRect)dirtyRect {
    // Drawing code here.
//}

@end
