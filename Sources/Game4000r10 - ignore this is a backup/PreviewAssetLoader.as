// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//PreviewAssetLoader

package 
{
    import flash.system.ApplicationDomain;
    import flash.system.LoaderContext;
    import flash.display.MovieClip;
    import flash.utils.Timer;
    import flash.display.Loader;
    import flash.events.Event;
    import flash.events.IOErrorEvent;
    import flash.events.SecurityErrorEvent;
    import flash.events.TimerEvent;
    import flash.display.LoaderInfo;
    import flash.display.*;
    import flash.events.*;
    import flash.system.*;
    import flash.net.*;
    import types.*;
    import flash.utils.*;

    public class PreviewAssetLoader 
    {

        private static var sharedDomain:ApplicationDomain;
        private static var sharedContext:LoaderContext;
        private static var pvNonce:String = String(uint((Math.random() * 0xFFFFFF)));

        private var pLoaderD:ApplicationDomain;
        private var pLoaderC:LoaderContext;
        private var loaderStack:Array = [];
        private var killStack:Array = [];
        private var timeoutMs:int = 15000;
        private var maxRetries:int = 1;
        private var efHandler:Function;
        private var mcPreview:MovieClip;
        private var rootClass:MovieClip;
        private var useSharedDomain:Boolean;
        private var pendingCallback:Function;
        private var pendingErrorCallback:Function;
        private var pendingLinkage:String;
        private var pendingType:String;
        private var currentRetries:int = 0;
        private var timeoutTimer:Timer;
        private var currentURL:String;
        private var activeLoader:Loader;

        public function PreviewAssetLoader(_arg_1:MovieClip, _arg_2:MovieClip, _arg_3:Boolean=true)
        {
            this.mcPreview = _arg_1;
            this.rootClass = _arg_2;
            this.useSharedDomain = _arg_3;
            if (this.useSharedDomain)
            {
                if (sharedDomain == null)
                {
                    sharedDomain = new ApplicationDomain(ApplicationDomain.currentDomain);
                    sharedContext = new LoaderContext(false, sharedDomain);
                };
                this.pLoaderD = sharedDomain;
                this.pLoaderC = sharedContext;
            }
            else
            {
                this.pLoaderD = new ApplicationDomain(ApplicationDomain.currentDomain);
                this.pLoaderC = new LoaderContext(false, this.pLoaderD);
            };
            this.timeoutTimer = new Timer(this.timeoutMs, 1);
            this.timeoutTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onTimeout, false, 0, true);
        }

        public static function clearSharedDomain():void
        {
            sharedDomain = null;
            sharedContext = null;
        }


        public function get applicationDomain():ApplicationDomain
        {
            return (this.pLoaderD);
        }

        private function bustURL(_arg_1:String):String
        {
            if (((_arg_1 == null) || (_arg_1.indexOf("file://") == 0)))
            {
                return (_arg_1);
            };
            var _local_2:String = ((_arg_1 + ((_arg_1.indexOf("?") < 0) ? "?pv=" : "&pv=")) + pvNonce);
            if (this.currentRetries > 0)
            {
                _local_2 = (_local_2 + ("&r=" + uint((Math.random() * 0xFFFFFF))));
            };
            return (_local_2);
        }

        public function loadAsset(_arg_1:String, _arg_2:String, _arg_3:String, _arg_4:Function, _arg_5:Function=null):void
        {
            this.clearLoaderStack();
            this.pendingCallback = _arg_4;
            this.pendingErrorCallback = _arg_5;
            this.pendingLinkage = _arg_2;
            this.pendingType = _arg_3;
            this.currentRetries = 0;
            this.currentURL = _arg_1;
            this.doLoad(_arg_1);
        }

        private function doLoad(url:String):void
        {
            var ldr:Loader = new AirLoader();
            var eventType:String = this.getEventType(this.pendingType);
            ldr.contentLoaderInfo.addEventListener(eventType, this.onLoadComplete, false, 0, true);
            ldr.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.onLoadError, false, 0, true);
            ldr.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onSecurityError, false, 0, true);
            try
            {
                ldr.load(new URLRequest(this.bustURL(url)), this.pLoaderC);
            }
            catch(e:Error)
            {
                handleError(("Load exception: " + e.message));
                return;
            };
            this.activeLoader = ldr;
            this.loaderStack.push(ldr);
            this.timeoutTimer.reset();
            this.timeoutTimer.start();
        }

        private function getEventType(_arg_1:String):String
        {
            switch (_arg_1)
            {
                case "weapon":
                case "armor":
                case "misc":
                    return (Event.INIT);
                default:
                    return (Event.COMPLETE);
            };
        }

        private function onLoadComplete(_arg_1:Event):void
        {
            if (((this.activeLoader == null) || (!(_arg_1.target == this.activeLoader.contentLoaderInfo))))
            {
                this.removeLoaderListeners(LoaderInfo(_arg_1.target));
                return;
            };
            this.timeoutTimer.stop();
            this.removeLoaderListeners(LoaderInfo(_arg_1.target));
            this.removeFromLoaderStack(_arg_1.target);
            this.activeLoader = null;
            if (this.pendingCallback != null)
            {
                this.pendingCallback(_arg_1, this.pendingLinkage, this.pendingType);
            };
            this.cleanup();
        }

        private function onLoadError(_arg_1:IOErrorEvent):void
        {
            if (((this.activeLoader == null) || (!(_arg_1.target == this.activeLoader.contentLoaderInfo))))
            {
                this.removeLoaderListeners(LoaderInfo(_arg_1.target));
                return;
            };
            this.timeoutTimer.stop();
            trace(("[Load] ERR PreviewAssetLoader IO: " + _arg_1.text));
            this.removeLoaderListeners(LoaderInfo(_arg_1.target));
            this.removeFromLoaderStack(_arg_1.target);
            this.activeLoader = null;
            if (this.currentRetries < this.maxRetries)
            {
                this.currentRetries++;
                this.doLoad(this.currentURL);
                return;
            };
            this.handleError(("IO Error: " + _arg_1.text));
        }

        private function onSecurityError(_arg_1:SecurityErrorEvent):void
        {
            if (((this.activeLoader == null) || (!(_arg_1.target == this.activeLoader.contentLoaderInfo))))
            {
                this.removeLoaderListeners(LoaderInfo(_arg_1.target));
                return;
            };
            this.timeoutTimer.stop();
            trace(("[Load] ERR PreviewAssetLoader security: " + _arg_1.text));
            this.removeLoaderListeners(LoaderInfo(_arg_1.target));
            this.removeFromLoaderStack(_arg_1.target);
            this.activeLoader = null;
            this.handleError(("Security Error: " + _arg_1.text));
        }

        private function onTimeout(_arg_1:TimerEvent):void
        {
            if (this.activeLoader == null)
            {
                return;
            };
            trace(("[Load] ERR PreviewAssetLoader: timeout for " + this.currentURL));
            if (this.currentRetries < this.maxRetries)
            {
                this.currentRetries++;
                this.clearLoaderStack();
                this.doLoad(this.currentURL);
                return;
            };
            this.handleError("Load timeout");
        }

        private function handleError(_arg_1:String):void
        {
            this.clearLoaderStack();
            if (this.pendingErrorCallback != null)
            {
                this.pendingErrorCallback(_arg_1);
            };
            this.cleanup();
        }

        private function cleanup():void
        {
            this.pendingCallback = null;
            this.pendingErrorCallback = null;
        }

        private function removeFromLoaderStack(_arg_1:Object):void
        {
            var _local_3:Loader;
            var _local_2:int = (this.loaderStack.length - 1);
            while (_local_2 >= 0)
            {
                _local_3 = this.loaderStack[_local_2];
                if (_local_3.contentLoaderInfo == _arg_1)
                {
                    this.loaderStack.splice(_local_2, 1);
                    return;
                };
                _local_2--;
            };
        }

        private function removeLoaderListeners(_arg_1:LoaderInfo):void
        {
            try
            {
                _arg_1.removeEventListener(Event.INIT, this.onLoadComplete);
                _arg_1.removeEventListener(Event.COMPLETE, this.onLoadComplete);
                _arg_1.removeEventListener(IOErrorEvent.IO_ERROR, this.onLoadError);
                _arg_1.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onSecurityError);
            }
            catch(e:Error)
            {
            };
        }

        public function clearLoaderStack():void
        {
            var _local_1:Loader;
            var _local_2:MovieClip;
            this.timeoutTimer.stop();
            this.activeLoader = null;
            while (this.loaderStack.length > 0)
            {
                _local_1 = this.loaderStack.shift();
                try
                {
                    this.removeLoaderListeners(_local_1.contentLoaderInfo);
                    _local_1.close();
                }
                catch(e:Error)
                {
                };
                try
                {
                    if (((!(_local_1.content == null)) && (_local_1.content is MovieClip)))
                    {
                        _local_2 = MovieClip(_local_1.content);
                        _local_2.stop();
                        if (((!(this.rootClass == null)) && ("recursiveStop" in this.rootClass)))
                        {
                            this.rootClass.recursiveStop(_local_2);
                        };
                    };
                }
                catch(e:Error)
                {
                };
                try
                {
                    _local_1.unloadAndStop(true);
                }
                catch(e:Error)
                {
                };
            };
        }

        public function addToKillStack(_arg_1:MovieClip):void
        {
            var _local_2:int;
            while (_local_2 < this.killStack.length)
            {
                if (this.killStack[_local_2].mc == _arg_1)
                {
                    return;
                };
                _local_2++;
            };
            this.killStack.push({
                "c":0,
                "mc":_arg_1
            });
        }

        public function processKillStack():void
        {
            var _local_1:int = (this.killStack.length - 1);
            while (_local_1 >= 0)
            {
                if (this.killStack[_local_1].c++ > 2)
                {
                    try
                    {
                        if (this.mcPreview.contains(this.killStack[_local_1].mc))
                        {
                            this.mcPreview.removeChild(this.killStack[_local_1].mc);
                        };
                    }
                    catch(e:Error)
                    {
                    };
                    this.killStack.splice(_local_1, 1);
                };
                _local_1--;
            };
        }

        public function get hasKillStackItems():Boolean
        {
            return (this.killStack.length > 0);
        }

        public function clearPreview():void
        {
            var _local_2:MovieClip;
            this.clearLoaderStack();
            var _local_1:int = (this.mcPreview.numChildren - 1);
            while (_local_1 >= 0)
            {
                _local_2 = (this.mcPreview.getChildAt(_local_1) as MovieClip);
                if (((!(_local_2 == null)) && ("fClose" in _local_2)))
                {
                    if (((!(this.rootClass == null)) && ("recursiveStop" in this.rootClass)))
                    {
                        this.rootClass.recursiveStop(_local_2);
                    };
                    try
                    {
                        _local_2.fClose();
                    }
                    catch(e:Error)
                    {
                    };
                    try
                    {
                        this.mcPreview.removeChild(_local_2);
                    }
                    catch(e:Error)
                    {
                    };
                }
                else
                {
                    this.mcPreview.removeChildAt(_local_1);
                };
                _local_1--;
            };
        }

        public function getDefinition(linkage:String):Class
        {
            try
            {
                return (this.pLoaderD.getDefinition(linkage) as Class);
            }
            catch(e:Error)
            {
                trace(("[Load] ERR PreviewAssetLoader: failed to get definition for " + linkage));
            };
            return (null);
        }

        public function resetDomain():void
        {
            if (!this.useSharedDomain)
            {
                this.pLoaderD = new ApplicationDomain(ApplicationDomain.currentDomain);
                this.pLoaderC = new LoaderContext(false, this.pLoaderD);
            };
        }

        public function dispose():void
        {
            this.clearLoaderStack();
            this.killStack = [];
            this.timeoutTimer.stop();
            this.timeoutTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onTimeout);
            this.timeoutTimer = null;
            this.pendingCallback = null;
            this.pendingErrorCallback = null;
            this.mcPreview = null;
            this.rootClass = null;
        }


    }
}//package 

