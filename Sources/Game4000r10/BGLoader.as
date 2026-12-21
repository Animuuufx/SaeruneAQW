// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//BGLoader

package 
{
    import flash.display.MovieClip;
    import flash.display.Loader;
    import flash.net.URLVariables;
    import flash.events.Event;
    import flash.system.ApplicationDomain;
    import flash.events.IOErrorEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.system.*;
    import flash.net.*;
    import types.*;

    public class BGLoader 
    {

        internal static var mcLogin:MovieClip;
        internal static var sUrl:String;
        internal static var sTitle:String = "";
        private static var titleLoader:Loader = null;


        public static function LoadBG(_arg_1:String, _arg_2:MovieClip, _arg_3:String, _arg_4:String):void
        {
            mcLogin = _arg_2;
            if (_arg_1.indexOf("file:") > -1)
            {
                sUrl = "https://content.aq.com/game/";
            }
            else
            {
                sUrl = _arg_1;
            };
            sTitle = _arg_4;
            loadTitle(_arg_3);
        }

        internal static function onDataComplete(_arg_1:Event):void
        {
            var _local_2:URLVariables = new URLVariables(_arg_1.target.data);
            if (_local_2.status == "success")
            {
                loadTitle(_local_2.sBG);
            }
            else
            {
                trace(("[Load] ERR gameversion check failed: " + _local_2.strReason));
            };
        }

        internal static function loadTitle(_arg_1:String):void
        {
            var _local_2:ApplicationDomain = new ApplicationDomain();
            trace(("[Load] title load start: " + _arg_1));
            if (_arg_1 != null)
            {
                titleLoader = new AirLoader();
                titleLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, onTitleComplete, false, 0, true);
                titleLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, onError, false, 0, true);
                titleLoader.load(new URLRequest(Game.vurl(((sUrl + "gamefiles/title/") + _arg_1))), new LoaderContext(false, _local_2));
            }
            else
            {
                Game.root["mcLogin"].gotoAndStop("GetLauncher");
            };
        }

        private static function cleanupTitleLoader():void
        {
            if (titleLoader != null)
            {
                titleLoader.contentLoaderInfo.removeEventListener(Event.COMPLETE, onTitleComplete);
                titleLoader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, onError);
                titleLoader = null;
            };
        }

        internal static function onTitleComplete(_arg_1:Event):void
        {
            trace("[Load] title loaded");
            cleanupTitleLoader();
            var _local_2:MovieClip = MovieClip(Loader(_arg_1.target.loader).content);
            mcLogin.mcTitle.removeChildAt(0);
            mcLogin.mcTitle.addChild(_local_2);
            mcLogin.mcLogo.txtTitle.htmlText = ('<font color="#FFB231">New Release:</font> ' + sTitle);
            mcLogin = null;
        }

        internal static function onError(_arg_1:IOErrorEvent):void
        {
            trace(("[Load] ERR BG load failed: " + _arg_1.text));
            cleanupTitleLoader();
        }


    }
}//package 

