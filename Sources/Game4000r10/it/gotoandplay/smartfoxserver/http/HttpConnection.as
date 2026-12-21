// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//it.gotoandplay.smartfoxserver.http.HttpConnection

package it.gotoandplay.smartfoxserver.http
{
    import flash.events.EventDispatcher;
    import flash.net.URLRequest;
    import flash.net.URLVariables;
    import flash.net.URLLoader;
    import flash.events.Event;
    import flash.events.IOErrorEvent;
    import flash.net.*;

    public class HttpConnection extends EventDispatcher 
    {

        private static const HANDSHAKE:String = "connect";
        private static const DISCONNECT:String = "disconnect";
        private static const CONN_LOST:String = "ERR#01";
        public static const HANDSHAKE_TOKEN:String = "#";
        private static const servletUrl:String = "BlueBox/HttpBox.do";
        private static const paramName:String = "sfsHttp";

        private var sessionId:String;
        private var connected:Boolean = false;
        private var ipAddr:String;
        private var port:int;
        private var webUrl:String;
        private var urlLoaderFactory:LoaderFactory;
        private var urlRequest:URLRequest;
        private var codec:IHttpProtocolCodec;

        public function HttpConnection()
        {
            this.codec = new RawProtocolCodec();
            this.urlLoaderFactory = new LoaderFactory(this.handleResponse, this.handleIOError);
        }

        public function getSessionId():String
        {
            return (this.sessionId);
        }

        public function isConnected():Boolean
        {
            return (this.connected);
        }

        public function connect(_arg_1:String, _arg_2:int=8080):void
        {
            this.ipAddr = _arg_1;
            this.port = _arg_2;
            this.webUrl = ((((("https://" + this.ipAddr) + ":") + this.port) + "/") + servletUrl);
            this.sessionId = null;
            this.urlRequest = new URLRequest(this.webUrl);
            this.urlRequest.method = URLRequestMethod.POST;
            this.send(HANDSHAKE);
        }

        public function close():void
        {
            this.send(DISCONNECT);
        }

        public function send(_arg_1:String):void
        {
            var _local_2:URLVariables;
            var _local_3:URLLoader;
            if ((((this.connected) || ((!(this.connected)) && (_arg_1 == HANDSHAKE))) || ((!(this.connected)) && (_arg_1 == "poll"))))
            {
                _local_2 = new URLVariables();
                _local_2[paramName] = this.codec.encode(this.sessionId, _arg_1);
                this.urlRequest.data = _local_2;
                _local_3 = this.urlLoaderFactory.getLoader();
                _local_3.data = _local_2;
                _local_3.load(this.urlRequest);
            };
        }

        private function handleResponse(_arg_1:Event):void
        {
            var _local_4:HttpEvent;
            var _local_2:URLLoader = (_arg_1.target as URLLoader);
            var _local_3:String = (_local_2.data as String);
            var _local_5:Object = {};
            if (_local_3.charAt(0) == HANDSHAKE_TOKEN)
            {
                if (this.sessionId == null)
                {
                    this.sessionId = this.codec.decode(_local_3);
                    this.connected = true;
                    _local_5.sessionId = this.sessionId;
                    _local_5.success = true;
                    _local_4 = new HttpEvent(HttpEvent.onHttpConnect, _local_5);
                    dispatchEvent(_local_4);
                }
                else
                {
                    trace("[Net] ERR HttpConnection: sessionId is being rewritten");
                };
            }
            else
            {
                if (_local_3.indexOf(CONN_LOST) == 0)
                {
                    _local_5.data = {};
                    _local_4 = new HttpEvent(HttpEvent.onHttpClose, _local_5);
                }
                else
                {
                    _local_5.data = _local_3;
                    _local_4 = new HttpEvent(HttpEvent.onHttpData, _local_5);
                };
                dispatchEvent(_local_4);
            };
        }

        private function handleIOError(_arg_1:IOErrorEvent):void
        {
            var _local_2:Object = {};
            _local_2.message = _arg_1.text;
            var _local_3:HttpEvent = new HttpEvent(HttpEvent.onHttpError, _local_2);
            dispatchEvent(_local_3);
        }


    }
}//package it.gotoandplay.smartfoxserver.http

