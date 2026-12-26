//
//  ViewController.swift
//  asn1decode
//
//  Created by Christof Rath on 12.08.21.
//

import Cocoa
import WebKit

class ViewController: NSViewController, WKUIDelegate, WKNavigationDelegate {
    
    var webView: WKWebView!
    var docToLoad: URL? { didSet { decodeDocument() } }
    private var isPageLoaded = false
    
    override func loadView() {
        let webConfiguration = WKWebViewConfiguration ();
        webConfiguration.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs");
        webView = WKWebView (frame: CGRect(x:0, y:0, width:1200, height:800), configuration:webConfiguration);
        webView.uiDelegate = self ;
        webView.navigationDelegate = self;
        view = webView;
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let url = Bundle.main.url(forResource: "index" , withExtension: "html" , subdirectory: "asn1js") {
            let path = url.deletingLastPathComponent();
            self.webView.loadFileURL(url , allowingReadAccessTo: path);
            self.view = webView;
            self.webView.evaluateJavaScript("document.getElementById('wantHex').checked=false;document.getElementById('trimHex').checked=false;");
        }
    }
    
    // The window only shows the bundled page, everything else belongs in the browser.
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url, !url.isFileURL else {
            decisionHandler(.allow)
            return
        }
        decisionHandler(.cancel)
        NSWorkspace.shared.open(url)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        isPageLoaded = true
        decodeDocument()
    }

    private func decodeDocument() {
        guard isPageLoaded, let url = docToLoad else { return }
        docToLoad = nil
        do {
            let content = try Data(contentsOf: url).base64EncodedString()
            webView.callAsyncJavaScript("""
                const { decodeBinaryString } = await import('./index.js');
                document.getElementById('area').value = '';
                decodeBinaryString(atob(content));
                """, arguments: ["content": content], in: nil, in: .page) { result in
                if case .failure(let error) = result {
                    self.presentError(error)
                }
            }
        } catch {
            presentError(error)
        }
    }

    override func keyDown(with event: NSEvent) {
        // 0x100 = NSEvent.ModifierFlags.deviceIndependentFlagsMask subset; besser use modifierFlags
        let isCmd = event.modifierFlags.contains(.command)
        let isEnter = event.keyCode == 36 || event.keyCode == 76 // Return (36) oder NumPad Enter (76)
        if isCmd && isEnter {
            webView.evaluateJavaScript("document.querySelector('#butDecode')?.click();", completionHandler: nil)
        } else {
            super.keyDown(with: event)
        }
    }
    
}

