//
//  ViewController.m
//  CategoryTest
//
//  Created by Sharker on 2025/6/1.
//

#import "ViewController.h"
#import "Person.h"

@interface ViewController ()

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    Person *p = [Person.alloc init];
    [p test];
}


@end
