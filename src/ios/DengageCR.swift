import UIKit
import Foundation
import Dengage
#if canImport(DengageGeofence)
import DengageGeofence
#endif

@objc(DengageCR)
public class DengageCR : CDVPlugin {

    private var inlineOverlayView: DengageInlineOverlayView?
    private var appStoryOverlayView: DengageAppStoryOverlayView?

    /// Cordova plugin methods run on the WebView thread. Event APIs should not.
    private func runEvent(_ command: CDVInvokedUrlCommand, _ work: @escaping () throws -> Void) {
        self.commandDelegate.run(inBackground: { [weak self] in
            guard let self = self else { return }
            do {
                try work()
                let pluginResult = CDVPluginResult(status: CDVCommandStatus_OK)
                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
            } catch {
                let pluginResult = CDVPluginResult(status: CDVCommandStatus_ERROR)
                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
            }
        })
    }

    // cordova-ios 8 does not accept an optional String in messageAs
    private func okResult(_ value: String?) -> CDVPluginResult {
        if let value = value {
            return CDVPluginResult(status: CDVCommandStatus_OK, messageAs: value)
        }
        return CDVPluginResult(status: CDVCommandStatus_OK)
    }

    @objc
    func promptForPushNotifications(_ command: CDVInvokedUrlCommand) {
        Dengage.promptForPushNotifications()

        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }


    @objc
    func promptForPushNotificationsWithCallback(_ command: CDVInvokedUrlCommand) {
        Dengage.promptForPushNotifications() {
            hasPermission in self.commandDelegate.send(CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: hasPermission), callbackId: command.callbackId)
        }
    }

    @objc
    func setPermission(_ command: CDVInvokedUrlCommand) {
        let permission: Bool = command.argument(at: 0) as? Bool ?? false
        
        Dengage.setUserPermission(permission: permission)
        
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }


    @objc
    func setContactKey(_ command: CDVInvokedUrlCommand) {
        let contactKey: String = stringArg(command, 0)

        Dengage.setContactKey(contactKey: contactKey)

        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: contactKey)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func setLogStatus(_ command: CDVInvokedUrlCommand) {
        let isVisible = boolArg(command, 0)

        Dengage.setLogStatus(isVisible: isVisible)

        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func setMobilePushToken(_ command: CDVInvokedUrlCommand) {
        let token: String = stringArg(command, 0)

        Dengage.setToken(token: token)

        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: token)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }


    @objc
    func getContactKey(_ command: CDVInvokedUrlCommand) {
        let contactKey = Dengage.getContactKey()
        let pluginResult:CDVPluginResult = self.okResult(contactKey)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }


    @objc
    func getMobilePushToken(_ command: CDVInvokedUrlCommand) {
        let token = Dengage.getDeviceToken()
        let pluginResult:CDVPluginResult = self.okResult(token)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func pageView (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.pageView(parameters: data)
        }
    }

    @objc
    func addToCart (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.addToCart(parameters: data)
        }
    }

    @objc
    func removeFromCart (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.removeFromCart(parameters: data)
        }
    }

    @objc
    func viewCart (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.viewCart(parameters: data)
        }
    }

    @objc
    func beginCheckout (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.beginCheckout(parameters: data)
        }
    }

    @objc
    func placeOrder (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.order(parameters: data)
        }
    }

    @objc
    func cancelOrder (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.cancelOrder(parameters: data)
        }
    }

    @objc
    func addToWishList (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.addToWithList(parameters: data)
        }
    }

    @objc
    func removeFromWishList (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.removeFromWithList(parameters: data)
        }
    }

    @objc
    func search (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let data = try self.objectArg(command, 0)
            try Dengage.search(parameters: data)
        }
    }

    @objc
    func sendDeviceEvent (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let tableName: String = self.stringArg(command, 0)
            let withData = try self.objectArg(command, 1)
            try Dengage.sendCustomEvent(eventTable: tableName as String, parameters: withData)
        }
    }

    @objc
    func getSubscription (_ command: CDVInvokedUrlCommand) -> Void {
        // Build subscription object similar to React Native implementation
        var subscription: [String: Any] = [:]
        
        subscription["integrationKey"] = Dengage.getIntegrationKey()
        subscription["token"] = Dengage.getDeviceToken() ?? ""
        subscription["appVersion"] = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        subscription["sdkVersion"] = Dengage.getSdkVersion() ?? ""
        subscription["deviceId"] = Dengage.getDeviceId()
        subscription["advertisingId"] = "" // Not available in iOS without additional setup
        subscription["carrierId"] = "" // Not directly available
        subscription["contactKey"] = Dengage.getContactKey()
        subscription["permission"] = Dengage.getPermission()
        subscription["trackingPermission"] = false
        subscription["tokenType"] = "I" // iOS
        subscription["webSubscription"] = ""
        subscription["testGroup"] = ""
        subscription["country"] = "" // Can be added if needed
        subscription["language"] = Locale.current.languageCode ?? ""
        subscription["timezone"] = TimeZone.current.identifier
        subscription["partnerDeviceId"] = "" // Can be retrieved if set
        subscription["locationPermission"] = "" // Can be added if needed
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: subscription, options: [])
            let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
            
            let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: jsonString)
            self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
        } catch {
            let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)
            self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
        }
    }

    @objc
    func getInboxMessages (_ command: CDVInvokedUrlCommand) -> Void {
        let offset: Int = command.argument(at: 0) as? Int ?? 10
        let limit: Int = command.argument(at: 1) as? Int ?? 20


        Dengage.getInboxMessages(offset: offset, limit: limit) { (result) in
            switch result {
            case .success(let resultType):
                do {
                    let encodedData = try JSONEncoder().encode(resultType)
                    let jsonString = String(data: encodedData,
                                            encoding: .utf8)

                    let pluginResult:CDVPluginResult = self.okResult(jsonString)

                    self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                } catch {
                    let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)
                    self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                }
                break;
            case .failure(let error): // Handle the error
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)

                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

                break;

            }
        }
    }

    @objc
    func deleteInboxMessage (_ command: CDVInvokedUrlCommand) -> Void {
        let id: String = stringArg(command, 0)


        Dengage.deleteInboxMessage(with: id as String) { (result) in
            switch result {
            case .success:
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: ["success": true, "id": id])
                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

                break;
            case .failure (let error):
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)

                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                break;
            }
        }
    }

    @objc
    func setInboxMessageAsClicked (_ command: CDVInvokedUrlCommand) -> Void {
        let id: String = stringArg(command, 0)


        Dengage.setInboxMessageAsClicked(with: id as String) { (result) in
            switch result {
            case .success:
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: ["success": true, "id": id])
                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

                break;
            case .failure (let error):
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)

                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                break;
            }
        }
    }


    @objc
    func handleNotificationActionBlock (_ command: CDVInvokedUrlCommand) {
        Dengage.handleNotificationActionBlock { (notificationResponse) in
            var response = [String:Any?]();
            response["actionIdentifier"] = notificationResponse.actionIdentifier

            var notification = [String:Any?]()
            notification["date"] = notificationResponse.notification.date.description

            var notificationReq = [String:Any?]()
            notificationReq["identifier"] = notificationResponse.notification.request.identifier

            if (notificationResponse.notification.request.trigger?.repeats != nil) {
                var notificationReqTrigger = [String:Any?]()
                notificationReqTrigger["repeats"] = notificationResponse.notification.request.trigger?.repeats ?? nil
                notificationReq["trigger"] = notificationReqTrigger
            }

            var reqContent = [String:Any?]()
            var contentAttachments = [Any]()
            for attachement in notificationResponse.notification.request.content.attachments {
                var contentAttachment = [String:Any?]()
                contentAttachment["identifier"] = attachement.identifier
                contentAttachment["url"] = attachement.url
                contentAttachment["type"] = attachement.type
                contentAttachments.append(contentAttachment)
            }
            reqContent["badge"] = notificationResponse.notification.request.content.badge
            reqContent["body"] = notificationResponse.notification.request.content.body
            reqContent["categoryIdentifier"] = notificationResponse.notification.request.content.categoryIdentifier
            reqContent["launchImageName"] = notificationResponse.notification.request.content.launchImageName
            // @NSCopying open var sound: UNNotificationSound? { get }
            //reqContent["sound"] = notificationResponse.notification.request.content.sound // this yet ignored, will include later.
            reqContent["subtitle"] = notificationResponse.notification.request.content.subtitle
            reqContent["threadIdentifier"] = notificationResponse.notification.request.content.threadIdentifier
            reqContent["title"] = notificationResponse.notification.request.content.title
            reqContent["userInfo"] = notificationResponse.notification.request.content.userInfo // todo: make sure it is RCTCovertible & doesn't break the code
            if #available(iOS 12.0, *) {
                reqContent["summaryArgument"] = notificationResponse.notification.request.content.summaryArgument
                reqContent["summaryArgumentCount"] = notificationResponse.notification.request.content.summaryArgumentCount
            }
            if #available(iOS 13.0, *) {
                reqContent["targetContentIdentifier"] = notificationResponse.notification.request.content.targetContentIdentifier
            }


            reqContent["attachments"] = contentAttachments
            notificationReq["content"] = reqContent
            notification["request"] = notificationReq
            response["notification"] = notification

            let pluginResult: CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: response)
            pluginResult.setKeepCallbackAs(true)
            self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

        }
    }

    @objc
    func setNavigation (_ command: CDVInvokedUrlCommand) -> Void {
        Dengage.setNavigation()
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

    }

    @objc
    func setNavigationWithName (_ command: CDVInvokedUrlCommand) -> Void {
        let screenName: String = stringArg(command, 0)

        if (screenName == "") {
            Dengage.setNavigation()
        } else {
            Dengage.setNavigation(screenName: screenName as String)
        }

        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

    }


    @objc
    func registerNotification (_ command: CDVInvokedUrlCommand)-> Void {
      Dengage.handleNotificationActionBlock { (notificationResponse) in
          var response = [String:Any?]();
          response["actionIdentifier"] = notificationResponse.actionIdentifier

          var notification = [String:Any?]()
          notification["date"] = notificationResponse.notification.date.description

          var notificationReq = [String:Any?]()
          notificationReq["identifier"] = notificationResponse.notification.request.identifier

          if (notificationResponse.notification.request.trigger?.repeats != nil) {
              var notificationReqTrigger = [String:Any?]()
              notificationReqTrigger["repeats"] = notificationResponse.notification.request.trigger?.repeats ?? nil
              notificationReq["trigger"] = notificationReqTrigger
          }

          var reqContent = [String:Any?]()
          var contentAttachments = [Any]()
          for attachement in notificationResponse.notification.request.content.attachments {
              var contentAttachment = [String:Any?]()
              contentAttachment["identifier"] = attachement.identifier
              contentAttachment["url"] = attachement.url
              contentAttachment["type"] = attachement.type
              contentAttachments.append(contentAttachment)
          }
          reqContent["badge"] = notificationResponse.notification.request.content.badge
          reqContent["body"] = notificationResponse.notification.request.content.body
          reqContent["categoryIdentifier"] = notificationResponse.notification.request.content.categoryIdentifier
          reqContent["launchImageName"] = notificationResponse.notification.request.content.launchImageName
          reqContent["subtitle"] = notificationResponse.notification.request.content.subtitle
          reqContent["threadIdentifier"] = notificationResponse.notification.request.content.threadIdentifier
          reqContent["title"] = notificationResponse.notification.request.content.title
          reqContent["userInfo"] = notificationResponse.notification.request.content.userInfo // todo: make sure it is RCTCovertible & doesn't break the code
          if #available(iOS 12.0, *) {
              reqContent["summaryArgument"] = notificationResponse.notification.request.content.summaryArgument
              reqContent["summaryArgumentCount"] = notificationResponse.notification.request.content.summaryArgumentCount
          }
          if #available(iOS 13.0, *) {
              reqContent["targetContentIdentifier"] = notificationResponse.notification.request.content.targetContentIdentifier
          }


          reqContent["attachments"] = contentAttachments
          notificationReq["content"] = reqContent
          notification["request"] = notificationReq
          response["notification"] = notification

          response["eventType"] = "PUSH_OPEN"
              //JSONSerialization.jsonObject(with: response)
          var convertedString = ""
          do {
                  let data =  try JSONSerialization.data(withJSONObject: response, options: JSONSerialization.WritingOptions.prettyPrinted)
              convertedString = String(data: data, encoding: String.Encoding.utf8) ?? ""
                } catch let myJSONError {
                    print(myJSONError)
                }
          let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: convertedString)

          pluginResult.setKeepCallbackAs(true)

          self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
       }
    }
    @objc
    func setTags(_ command: CDVInvokedUrlCommand) -> Void {
        guard let data = jsonValue(command, 0) as? [[String: Any]] else {
            sendError(command, "tags must be an array")
            return
        }

        var tags: [TagItem] = []
        for tag in data {
            guard let tagName = tag["tagName"] as? String, let tagValue = tag["tagValue"] as? String else { continue }
            let tagItem:TagItem = TagItem.init(
                tagName: tagName,
                tagValue: tagValue,
                changeTime: tag["changeTime"] as? Date,
                removeTime: tag["removeTime"] as? Date,
                changeValue: tag["changeValue"] as? String
            )
            tags.append(tagItem)
        }
        Dengage.setTags(tags)

        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    private func sendToken(_ token: String ){
        Dengage.setToken(token: token)
    }
    
    @objc
      func setCategoryPath(_ command: CDVInvokedUrlCommand) {
          let path: String = stringArg(command, 0)

          Dengage.setCategory(path: path as String)
          
          let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

          self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

      }
      
    @objc
      func setCartItemCount(_ command: CDVInvokedUrlCommand) {
          let count: String = stringArg(command, 0)

          Dengage.setCart(itemCount: count as String)
          
          let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

          self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

      }
      
    @objc
      func setCartAmount(_ command: CDVInvokedUrlCommand) {
          let amount: String = stringArg(command, 0)

          Dengage.setCart(amount: amount as String)
          
          let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

          self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

      }
      
    @objc
      func setState(_ command: CDVInvokedUrlCommand) {
          let state: String = stringArg(command, 0)

          Dengage.setState(name: state as String)
          
          let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

          self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

      }
      
    @objc
      func setCity(_ command: CDVInvokedUrlCommand) {
          let city: String = stringArg(command, 0)

          Dengage.setCity(name: city as String)
          
          let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

          self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

      }
      
    @objc
      func showRealTimeInApp (_ command: CDVInvokedUrlCommand) -> Void {
          do {
              let screenName = stringArg(command, 0)
              let withData = try objectArg(command, 1)

              Dengage.showRealTimeInApp(screenName: screenName as String , params: withData.compactMapValues { $0 as? String })
              
              let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

              self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

          } catch {
              sendError(command, error.localizedDescription)
          }
      }

    @objc
    func showInAppInline(_ command: CDVInvokedUrlCommand) {
        guard let payload = command.argument(at: 0) as? [String: Any] else {
            let result = CDVPluginResult(status: .error, messageAs: "payload is required")
            self.commandDelegate.send(result, callbackId: command.callbackId)
            return
        }

        let propertyId = (payload["propertyId"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let screenName = (payload["screenName"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let boundsDict = payload["bounds"] as? [String: Any]
        let customParams = stringDictionary(from: payload["customParams"])

        guard !propertyId.isEmpty, !screenName.isEmpty else {
            let result = CDVPluginResult(status: .error, messageAs: "propertyId and screenName are required")
            self.commandDelegate.send(result, callbackId: command.callbackId)
            return
        }

        let inlineBounds = rectangle(from: boundsDict)

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            guard let container = self.webView?.superview ?? self.viewController?.view else {
                let result = CDVPluginResult(status: .error, messageAs: "Unable to attach inline view")
                self.commandDelegate.send(result, callbackId: command.callbackId)
                return
            }

            self.inlineOverlayView?.removeFromSuperview()
            let overlay = DengageInlineOverlayView()
            overlay.configure(bounds: inlineBounds, propertyId: propertyId, screenName: screenName, customParams: customParams)
            container.addSubview(overlay)
            self.inlineOverlayView = overlay

            let successResult = CDVPluginResult(status: .ok)
            self.commandDelegate.send(successResult, callbackId: command.callbackId)
        }
    }

    @objc
    func hideInAppInline(_ command: CDVInvokedUrlCommand) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.inlineOverlayView?.removeFromSuperview()
            self.inlineOverlayView = nil
            let result = CDVPluginResult(status: .ok)
            self.commandDelegate.send(result, callbackId: command.callbackId)
        }
    }

    @objc
    func showAppStory(_ command: CDVInvokedUrlCommand) {
        guard let payload = command.argument(at: 0) as? [String: Any] else {
            let result = CDVPluginResult(status: .error, messageAs: "payload is required")
            self.commandDelegate.send(result, callbackId: command.callbackId)
            return
        }

        let propertyId = (payload["propertyId"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let screenName = (payload["screenName"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let boundsDict = payload["bounds"] as? [String: Any]
        let customParams = stringDictionary(from: payload["customParams"])

        guard !propertyId.isEmpty, !screenName.isEmpty else {
            let result = CDVPluginResult(status: .error, messageAs: "propertyId and screenName are required")
            self.commandDelegate.send(result, callbackId: command.callbackId)
            return
        }

        let storyBounds = rectangle(from: boundsDict)

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            guard let container = self.webView?.superview ?? self.viewController?.view else {
                let result = CDVPluginResult(status: .error, messageAs: "Unable to attach app story")
                self.commandDelegate.send(result, callbackId: command.callbackId)
                return
            }

            self.appStoryOverlayView?.removeFromSuperview()
            let overlay = DengageAppStoryOverlayView()
            overlay.configure(bounds: storyBounds, propertyId: propertyId, screenName: screenName, customParams: customParams)
            container.addSubview(overlay)
            self.appStoryOverlayView = overlay

            let successResult = CDVPluginResult(status: .ok)
            self.commandDelegate.send(successResult, callbackId: command.callbackId)
        }
    }

    @objc
    func hideAppStory(_ command: CDVInvokedUrlCommand) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.appStoryOverlayView?.removeFromSuperview()
            self.appStoryOverlayView = nil
            let result = CDVPluginResult(status: .ok)
            self.commandDelegate.send(result, callbackId: command.callbackId)
        }
    }

    private func rectangle(from dict: [String: Any]?) -> CGRect {
        if let dict = dict {
            let left = CGFloat((dict["left"] as? NSNumber)?.doubleValue ?? 0)
            let top = CGFloat((dict["top"] as? NSNumber)?.doubleValue ?? 0)
            let width = CGFloat((dict["width"] as? NSNumber)?.doubleValue ?? 0)
            let height = CGFloat((dict["height"] as? NSNumber)?.doubleValue ?? 0)
            let resolvedWidth = width > 0 ? width : (self.webView?.bounds.width ?? 0)
            let resolvedHeight = height > 0 ? height : (self.webView?.bounds.height ?? 0)
            return CGRect(x: left, y: top, width: resolvedWidth, height: resolvedHeight)
        }

        if let bounds = self.webView?.bounds {
            return bounds
        }

        return self.viewController?.view.bounds ?? .zero
    }

    private func stringDictionary(from value: Any?) -> [String: String]? {
        guard let dict = value as? [String: Any] else {
            return nil
        }

        var result: [String: String] = [:]
        for (key, rawValue) in dict {
            result[key] = "\(rawValue)"
        }

        return result.isEmpty ? nil : result
    }
    
    @objc
        func setPartnerDeviceId(_ command: CDVInvokedUrlCommand) {
            let adid: String = stringArg(command, 0)
          
            Dengage.setPartnerDeviceId(adid: adid as String)
            
            let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

            self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

        }

          @objc
        func setInAppLinkConfiguration(_ command: CDVInvokedUrlCommand) {
            let deeplink: String = stringArg(command, 0)


            Dengage.inAppLinkConfiguration(deeplink: deeplink as String)

            let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)

            self.commandDelegate.send(pluginResult, callbackId: command.callbackId)

        }

    @objc
    func getLastPushPayload(_ command: CDVInvokedUrlCommand) {
        let payload = Dengage.getLastPushPayload()
        let pluginResult:CDVPluginResult = self.okResult(payload)

        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func registerInAppLinkReceiver (_ command: CDVInvokedUrlCommand)-> Void {
        Dengage.handleInAppDeeplink{ (inapplink) in
          var response = [String:Any?]();
         response["eventType"] = "INAPP_CLICK_LINK"
            response["targetUrl"] = inapplink
              //JSONSerialization.jsonObject(with: response)
          var convertedString = ""
          do {
                  let data =  try JSONSerialization.data(withJSONObject: response, options: JSONSerialization.WritingOptions.prettyPrinted)
              convertedString = String(data: data, encoding: String.Encoding.utf8) ?? ""
                } catch let myJSONError {
                    print(myJSONError)
                }
          let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: convertedString)

          pluginResult.setKeepCallbackAs(true)

          self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
       }
    }

    @objc
    func sendCustomEvent (_ command: CDVInvokedUrlCommand) -> Void {
        runEvent(command) {
            let eventTable: String = self.stringArg(command, 0)
            let withParameters = try self.objectArg(command, 2)
            try Dengage.sendCustomEvent(eventTable: eventTable as String, parameters: withParameters)
        }
    }

    @objc
    func setCart (_ command: CDVInvokedUrlCommand) -> Void {
        guard let cart = jsonValue(command, 0) as? [String: Any],
              let items = cart["items"] as? [[String: Any]] else {
            let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: "Cart items not found")
            self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
            return
        }
        
        var cartItems: [CartItem] = []
        for itemDict in items {
            guard let productId = (itemDict["productId"] as? String) ?? (itemDict["product_id"] as? String),
                  let productVariantId = (itemDict["productVariantId"] as? String) ?? (itemDict["product_variant_id"] as? String),
                  let categoryPath = (itemDict["categoryPath"] as? String) ?? (itemDict["category_path"] as? String) else {
                continue
            }
            
            let price = (itemDict["price"] as? Int) ?? ((itemDict["price"] as? NSNumber)?.intValue ?? 0)
            let discountedPrice = (itemDict["discountedPrice"] as? Int) ?? ((itemDict["discounted_price"] as? Int) ?? ((itemDict["discounted_price"] as? NSNumber)?.intValue ?? 0))
            let hasDiscount = (itemDict["hasDiscount"] as? Bool) ?? ((itemDict["has_discount"] as? Bool) ?? false)
            let hasPromotion = (itemDict["hasPromotion"] as? Bool) ?? ((itemDict["has_promotion"] as? Bool) ?? false)
            let quantity = (itemDict["quantity"] as? Int) ?? ((itemDict["quantity"] as? NSNumber)?.intValue ?? 0)
            let attributes = (itemDict["attributes"] as? [String: String]) ?? [:]
            
            let cartItem = CartItem(
                productId: productId,
                productVariantId: productVariantId,
                categoryPath: categoryPath,
                price: price,
                discountedPrice: discountedPrice,
                hasDiscount: hasDiscount,
                hasPromotion: hasPromotion,
                quantity: quantity,
                attributes: attributes
            )
            cartItems.append(cartItem)
        }
        
        let cartObj = Cart(items: cartItems)
        Dengage.setCart(cart: cartObj)
        
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: true)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func getCart (_ command: CDVInvokedUrlCommand) -> Void {
        let cart = Dengage.getCart()
        var cartDict: [String: Any] = [:]
        
        // Convert items
        var itemsArray: [[String: Any]] = []
        for item in cart.items {
            var itemDict: [String: Any] = [:]
            itemDict["productId"] = item.productId
            itemDict["productVariantId"] = item.productVariantId
            itemDict["categoryPath"] = item.categoryPath
            itemDict["price"] = item.price
            itemDict["discountedPrice"] = item.discountedPrice
            itemDict["hasDiscount"] = item.hasDiscount
            itemDict["hasPromotion"] = item.hasPromotion
            itemDict["quantity"] = item.quantity
            itemDict["attributes"] = item.attributes
            itemDict["effectivePrice"] = item.effectivePrice
            itemDict["lineTotal"] = item.lineTotal
            itemDict["discountedLineTotal"] = item.discountedLineTotal
            itemDict["effectiveLineTotal"] = item.effectiveLineTotal
            itemDict["categorySegments"] = item.categorySegments
            itemDict["categoryRoot"] = item.categoryRoot
            itemsArray.append(itemDict)
        }
        cartDict["items"] = itemsArray
        
        // Convert summary using JSON encoding
        do {
            let summaryData = try JSONEncoder().encode(cart.summary)
            if let summaryDict = try JSONSerialization.jsonObject(with: summaryData) as? [String: Any] {
                cartDict["summary"] = summaryDict
            }
        } catch {
            print("Error encoding CartSummary: \(error)")
        }
        
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: cartDict)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func getSdkParameters (_ command: CDVInvokedUrlCommand) -> Void {
        if let sdkParams = Dengage.getSdkParameters() {
            do {
                let encoder = JSONEncoder()
                let jsonData = try encoder.encode(sdkParams)
                if var paramsDict = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
                    if let expiredInterval = paramsDict["expiredMessagesFetchIntervalInMin"] as? Int {
                        paramsDict["expiredMessagesFetchIntervalInMin"] = expiredInterval
                    }
                    if let minSecBetween = paramsDict["inAppMinSecBetweenMessages"] as? Int {
                        paramsDict["inAppMinSecBetweenMessages"] = minSecBetween
                    }
                    let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: paramsDict)
                    self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                } else {
                    let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: [:])
                    self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                }
            } catch {
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)
                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
            }
        } else {
            let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: [:])
            self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
        }
    }

    @objc
    func setInAppDeviceInfo (_ command: CDVInvokedUrlCommand) -> Void {
        let key: String = stringArg(command, 0)
        let value: String = stringArg(command, 1)
        
        Dengage.setInAppDeviceInfo(key: key, value: value)
        
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func clearInAppDeviceInfo (_ command: CDVInvokedUrlCommand) -> Void {
        Dengage.clearInAppDeviceInfo()
        
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func getInAppDeviceInfo (_ command: CDVInvokedUrlCommand) -> Void {
        let inAppDeviceInfo = Dengage.getInAppDeviceInfo()
        
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: inAppDeviceInfo)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func deleteAllInboxMessages (_ command: CDVInvokedUrlCommand) -> Void {
        Dengage.deleteAllInboxMessages { (result) in
            switch result {
            case .success:
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: true)
                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                break;
            case .failure (let error):
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)
                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                break;
            }
        }
    }

    @objc
    func setAllInboxMessageAsClicked (_ command: CDVInvokedUrlCommand) -> Void {
        Dengage.setAllInboxMessageAsClicked { (result) in
            switch result {
            case .success:
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: true)
                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                break;
            case .failure (let error):
                let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)
                self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
                break;
            }
        }
    }

    @objc
    func getDeviceId (_ command: CDVInvokedUrlCommand) -> Void {
        let deviceId = Dengage.getDeviceId()
        let pluginResult:CDVPluginResult = self.okResult(deviceId)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func setDeviceId (_ command: CDVInvokedUrlCommand) -> Void {
        let deviceId: String = stringArg(command, 0)
        Dengage.setDeviceId(applicationIdentifier: deviceId)
        
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func setLanguage (_ command: CDVInvokedUrlCommand) -> Void {
        let language: String = stringArg(command, 0)
        Dengage.setLanguage(language: language)
        
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func setDevelopmentStatus (_ command: CDVInvokedUrlCommand) -> Void {
        let isDebug: Bool = boolArg(command, 0)
        Dengage.setDevelopmentStatus(isDebug: isDebug)
        
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func getSdkVersion (_ command: CDVInvokedUrlCommand) -> Void {
        let version = Dengage.getSdkVersion() ?? ""
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: version)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func requestLocationPermissions (_ command: CDVInvokedUrlCommand) -> Void {
#if canImport(DengageGeofence)
        DengageGeofence.requestLocationPermissions()
#endif
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func getIntegrationKey (_ command: CDVInvokedUrlCommand) -> Void {
        let integrationKey = Dengage.getIntegrationKey()
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: integrationKey)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func getPermission (_ command: CDVInvokedUrlCommand) -> Void {
        let permission = Dengage.getPermission()
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: permission)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func resetAppBadge (_ command: CDVInvokedUrlCommand) -> Void {
        // iOS doesn't have resetAppBadge, this is Android only
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_ERROR, messageAs: "resetAppBadge is Android only")
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func getUserPermission (_ command: CDVInvokedUrlCommand) -> Void {
        getPermission(command)
    }

    @objc
    func setUserPermission (_ command: CDVInvokedUrlCommand) -> Void {
        setPermission(command)
    }

    @objc
    func setTrackingPermission (_ command: CDVInvokedUrlCommand) -> Void {
        let permission: Bool = command.argument(at: 0) as? Bool ?? false
        Dengage.setTrackingPermission(trackingPermission: permission)
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func getTrackingPermission (_ command: CDVInvokedUrlCommand) -> Void {
        let permission = DengageLocalStorage.shared.value(for: .trackingPermission) as? Bool ?? true
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK, messageAs: permission)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func startGeofence (_ command: CDVInvokedUrlCommand) -> Void {
#if canImport(DengageGeofence)
        DengageGeofence.startGeofence()
#endif
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func stopGeofence (_ command: CDVInvokedUrlCommand) -> Void {
#if canImport(DengageGeofence)
        DengageGeofence.stopGeofence()
#endif
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func registerForRemoteNotifications (_ command: CDVInvokedUrlCommand) -> Void {
        let enable: Bool = command.argument(at: 0) as? Bool ?? true
        Dengage.set(permission: enable)
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func setIntegrationKey (_ command: CDVInvokedUrlCommand) -> Void {
        let key: String = command.argument(at: 0) as? String ?? ""
        Dengage.setIntegrationKey(key: key)
        let pluginResult:CDVPluginResult = CDVPluginResult.init(status: CDVCommandStatus_OK)
        self.commandDelegate.send(pluginResult, callbackId: command.callbackId)
    }

    @objc
    func removeInAppMessageDisplay(_ command: CDVInvokedUrlCommand) {
        Dengage.removeInAppMessageDisplay()
        sendOk(command)
    }

    @objc
    func setLocationPermission(_ command: CDVInvokedUrlCommand) {
        Dengage.setLocationPermission(status: command.argument(at: 0) as? String ?? "")
        sendOk(command)
    }

    @objc
    func getInboxChannelMessages(_ command: CDVInvokedUrlCommand) {
        let limit = command.argument(at: 0) as? Int ?? 20
        Dengage.getInboxChannelMessages(limit: limit) { result in
            do {
                let messages = try result.get().map { message -> [String: Any] in
                    let buttons: [[String: Any]] = (message.data.ctaButtons ?? []).map { cta in
                        let button: [String: Any?] = [
                            "buttonId": cta.buttonId,
                            "label": cta.label,
                            "iosDeeplink": cta.iosDeeplink,
                            "androidDeeplink": cta.androidDeeplink,
                            "webUrl": cta.webUrl
                        ]
                        return button.compactMapValues { $0 }
                    }
                    let data: [String: Any?] = [
                        "title": message.data.title,
                        "message": message.data.message,
                        "imageUrl": message.data.imageUrl,
                        "isPinned": message.data.isPinned,
                        "receiveDate": message.data.receiveDate,
                        "messageDetails": message.data.messageDetails,
                        "ctaButtons": buttons
                    ]
                    return [
                        "id": message.id,
                        "isRead": message.isRead,
                        "priority": message.priority,
                        "isDeleted": message.isDeleted,
                        "data": data.compactMapValues { $0 }
                    ]
                }
                let json = try JSONSerialization.data(withJSONObject: messages)
                self.commandDelegate.send(
                    CDVPluginResult(status: CDVCommandStatus_OK, messageAs: String(data: json, encoding: .utf8) ?? "[]"),
                    callbackId: command.callbackId)
            } catch {
                self.sendError(command, error.localizedDescription)
            }
        }
    }

    @objc
    func sendInboxChannelEvents(_ command: CDVInvokedUrlCommand) {
        var events = [DengageInboxChannelEvent]()
        for item in command.argument(at: 0) as? [[String: Any]] ?? [] {
            guard let code = item["eventType"] as? String,
                  let type = DengageInboxChannelEventType(rawValue: code),
                  let messageId = item["messageId"] as? String else {
                sendError(command, "eventType (IM, OP, CL, DT) and messageId are required")
                return
            }
            events.append(DengageInboxChannelEvent(eventType: type,
                                                   messageId: messageId,
                                                   messageDetails: item["messageDetails"] as? String))
        }
        if events.isEmpty {
            sendOk(command)
            return
        }
        Dengage.sendInboxChannelEvents(events) { result in
            switch result {
            case .success: self.sendOk(command)
            case .failure(let error): self.sendError(command, error.localizedDescription)
            }
        }
    }

    private func sendOk(_ command: CDVInvokedUrlCommand) {
        commandDelegate.send(CDVPluginResult(status: CDVCommandStatus_OK), callbackId: command.callbackId)
    }

    private func sendError(_ command: CDVInvokedUrlCommand, _ message: String) {
        commandDelegate.send(CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: message), callbackId: command.callbackId)
    }

    // Android-only APIs: answer on iOS too, so JavaScript callbacks never hang.
    @objc
    func onMessageReceived(_ command: CDVInvokedUrlCommand) {
        sendError(command, "onMessageReceived is Android only")
    }

    @objc
    func setFirebaseIntegrationKey(_ command: CDVInvokedUrlCommand) {
        sendError(command, "setFirebaseIntegrationKey is Android only")
    }

    // MARK: - Arguments. JavaScript may pass objects or JSON strings (Android accepts both).

    private func jsonValue(_ command: CDVInvokedUrlCommand, _ index: UInt) -> Any? {
        let value = command.argument(at: index)
        guard let text = value as? String, let data = text.data(using: .utf8) else { return value }
        return try? JSONSerialization.jsonObject(with: data)
    }

    private func objectArg(_ command: CDVInvokedUrlCommand, _ index: UInt) throws -> [String: Any] {
        guard let object = jsonValue(command, index) as? [String: Any] else {
            throw NSError(domain: "DengageCR", code: 1, userInfo: [NSLocalizedDescriptionKey: "argument \(index) must be an object"])
        }
        return object
    }

    private func stringArg(_ command: CDVInvokedUrlCommand, _ index: UInt) -> String {
        let value = command.argument(at: index)
        if let text = value as? String { return text }
        return (value as? NSNumber)?.stringValue ?? ""
    }

    private func boolArg(_ command: CDVInvokedUrlCommand, _ index: UInt) -> Bool {
        let value = command.argument(at: index)
        if let text = value as? String { return text.lowercased() == "true" }
        return (value as? NSNumber)?.boolValue ?? false
    }
}
