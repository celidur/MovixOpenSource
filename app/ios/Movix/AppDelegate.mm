#import "AppDelegate.h"

// Movix-Swift.h declare toutes les classes @objc du module, dont CastModule
// (RCTEventEmitter <GCKRemoteMediaClientListener, GCKSessionManagerListener>),
// le controleur PiP et MovixMediaSchemeHandler (WKURLSchemeHandler). Swift ne
// forward-declare que les types de son propre module : ces frameworks doivent
// etre visibles avant l'en-tete genere.
#import <AVKit/AVKit.h>
#import <GoogleCast/GoogleCast.h>
#import <React/RCTEventEmitter.h>
#import <WebKit/WebKit.h>

#import "Movix-Swift.h"

#import <React/RCTBundleURLProvider.h>
#import <React/RCTLinkingManager.h>

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
  [CastBootstrap configure];

  self.moduleName = @"Movix";
  self.initialProps = @{};
  // React Native démarre à la connexion de la scène (SceneDelegate) : sous le
  // cycle de vie UIScene, le lien qui a lancé l'app n'est connu qu'à ce moment.
  return YES;
}

- (void)startReactNativeInScene:(UIWindowScene *)scene launchOptions:(NSDictionary *)launchOptions
{
  if (self.window == nil) {
    [super application:UIApplication.sharedApplication didFinishLaunchingWithOptions:launchOptions];
  }
  self.window.windowScene = scene;
  [self.window makeKeyAndVisible];
}

- (NSURL *)sourceURLForBridge:(RCTBridge *)bridge
{
  return [self bundleURL];
}

- (NSURL *)bundleURL
{
#if DEBUG
  return [[RCTBundleURLProvider sharedSettings] jsBundleURLForBundleRoot:@"index"];
#else
  return [[NSBundle mainBundle] URLForResource:@"main" withExtension:@"jsbundle"];
#endif
}

@end

@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene
    willConnectToSession:(UISceneSession *)session
                 options:(UISceneConnectionOptions *)connectionOptions
{
  // Même forme que les launchOptions historiques, lue par Linking.getInitialURL.
  NSMutableDictionary *launchOptions = [NSMutableDictionary new];
  NSURL *url = connectionOptions.URLContexts.anyObject.URL;
  if (url != nil) {
    launchOptions[UIApplicationLaunchOptionsURLKey] = url;
  }
  NSUserActivity *activity = connectionOptions.userActivities.anyObject;
  if (activity != nil) {
    launchOptions[UIApplicationLaunchOptionsUserActivityDictionaryKey] = @{
      UIApplicationLaunchOptionsUserActivityTypeKey : activity.activityType,
      @"UIApplicationLaunchOptionsUserActivityKey" : activity,
    };
  }

  AppDelegate *appDelegate = (AppDelegate *)UIApplication.sharedApplication.delegate;
  [appDelegate startReactNativeInScene:(UIWindowScene *)scene launchOptions:launchOptions];
}

- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)URLContexts
{
  for (UIOpenURLContext *context in URLContexts) {
    [RCTLinkingManager application:UIApplication.sharedApplication openURL:context.URL options:@{}];
  }
}

- (void)scene:(UIScene *)scene continueUserActivity:(NSUserActivity *)userActivity
{
  [RCTLinkingManager application:UIApplication.sharedApplication
            continueUserActivity:userActivity
              restorationHandler:^(NSArray<id<UIUserActivityRestoring>> *objects){
              }];
}

@end
