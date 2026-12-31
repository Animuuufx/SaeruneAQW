// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LoaderMC

package 
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.events.UncaughtErrorEvent;
    import flash.display.Loader;
    import flash.events.Event;
    import flash.events.ProgressEvent;
    import flash.events.IOErrorEvent;
    import flash.events.SecurityErrorEvent;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.system.*;
    import flash.net.*;
    import types.*;

    public class LoaderMC extends MovieClip 
    {

        public var btnCancel:SimpleButton;
        public var mcPct:TextField;
        public var strLoad:TextField;
        internal var mcDest:MovieClip;
        internal var isEvent:Boolean = false;
        private var rootClass:MovieClip;
        public var history:Object = {};
        private var _file:String;
        private var loadSeq:int = 0;

        public function LoaderMC(_arg_1:MovieClip)
        {
            this.btnCancel.addEventListener(MouseEvent.CLICK, this.onCancelClick);
            this.rootClass = _arg_1;
        }

        public function loadFile(_arg_1:MovieClip, _arg_2:String, _arg_3:String, _arg_4:Boolean=false):void
        {
            this._file = _arg_2;
            var _local_5:Number = new Date().getTime();
            if ((((_arg_2.indexOf("https://") == -1) && (_arg_2.indexOf("http://") == -1)) && (_arg_2.indexOf("file://") == -1)))
            {
                _arg_2 = (Game.serverFilePath + _arg_2);
            };
            this.isEvent = _arg_4;
            if (_arg_3 != "Inline Asset")
            {
                MovieClip(Game.root).addChild(this);
            };
            this.mcDest = _arg_1;
            var _local_6:* = new AirLoader();
            _local_6.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, this.onContentError, false, 0, true);
            _local_6.contentLoaderInfo.addEventListener(Event.INIT, this.onFileLoadComplete, false, 0, true);
            _local_6.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onFileLoadComplete, false, 0, true);
            _local_6.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS, this.onFileLoadProgress, false, 0, true);
            _local_6.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.onFileLoadError, false, 0, true);
            _local_6.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onFileLoadSecurityError, false, 0, true);
            this.history[((_arg_2 + "#") + ++this.loadSeq)] = {
                "ts":_local_5,
                "ldr":_local_6,
                "dest":_arg_1,
                "evt":_arg_4
            };
            trace(("[Load] LoaderMC loadFile: " + _arg_2));
            _local_6.load(new URLRequest(Game.vurl(_arg_2)), new LoaderContext(false, new ApplicationDomain(ApplicationDomain.currentDomain)));
        }

        private function onContentError(_arg_1:UncaughtErrorEvent):void
        {
            var _local_2:Error;
            _arg_1.preventDefault();
            _arg_1.stopImmediatePropagation();
            try
            {
                _local_2 = (_arg_1.error as Error);
                trace(("[Load] ERR LoaderMC suppressed: " + ((_local_2 != null) ? _local_2.message : String(_arg_1.error))));
            }
            catch(e2:Error)
            {
            };
        }

        private function onFileLoadComplete(_arg_1:Event):void
        {
            var _local_6:String;
            var _local_2:* = this.rootClass.world;
            var _local_3:Loader = Loader(_arg_1.target.loader);
            var _local_4:MovieClip = this.mcDest;
            var _local_5:Boolean = this.isEvent;
            try
            {
                for (_local_6 in this.history)
                {
                    if (this.history[_local_6].ldr == _local_3)
                    {
                        if (this.history[_local_6].dest != null)
                        {
                            _local_4 = this.history[_local_6].dest;
                        };
                        _local_5 = this.history[_local_6].evt;
                        delete this.history[_local_6];
                    };
                };
            }
            catch(e:Error)
            {
            };
            _local_3.contentLoaderInfo.removeEventListener(Event.INIT, this.onFileLoadComplete);
            _local_3.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onFileLoadComplete);
            _local_3.contentLoaderInfo.removeEventListener(ProgressEvent.PROGRESS, this.onFileLoadProgress);
            _local_3.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, this.onFileLoadError);
            _local_3.contentLoaderInfo.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onFileLoadSecurityError);
            try
            {
                if (((!(_local_3.content == null)) && (!(_local_4 == null))))
                {
                    _local_4.addChild(_local_3.content);
                };
            }
            catch(e:Error)
            {
            };
            if (((_local_5) && (!(_local_2 == null))))
            {
                trace("[Load] LoaderMC fileLoaded event -> world");
                _local_2.mapEventTrigger({
                    "cmd":"fileLoaded",
                    "args":{"loc":"default"}
                });
            };
            this.isEvent = false;
            this.mcDest = null;
            try
            {
                MovieClip(parent).removeChild(this);
            }
            catch(e:Error)
            {
            };
        }

        private function onFileLoadProgress(_arg_1:ProgressEvent):void
        {
            var _local_2:int = int(Math.floor(((_arg_1.bytesLoaded / _arg_1.bytesTotal) * 100)));
            if (_arg_1.bytesTotal <= 0)
            {
                _local_2 = 0;
            };
            this.strLoad.text = "Loading!";
            this.mcPct.text = (_local_2 + "%");
        }

        private function onFileLoadError(_arg_1:IOErrorEvent):void
        {
            trace(("[Load] ERR LoaderMC IO: " + _arg_1.text));
            this.strLoad.text = "Load Error";
            this.signalEventLoadDone(Loader(_arg_1.target.loader));
            this.cleanupLoader(Loader(_arg_1.target.loader));
        }

        private function onFileLoadSecurityError(_arg_1:SecurityErrorEvent):void
        {
            trace(("[Load] ERR LoaderMC security: " + _arg_1.text));
            this.strLoad.text = "Security Error";
            this.signalEventLoadDone(Loader(_arg_1.target.loader));
            this.cleanupLoader(Loader(_arg_1.target.loader));
        }

        private function signalEventLoadDone(_arg_1:Loader):void
        {
            var _local_2:Boolean;
            var _local_3:Boolean;
            var _local_4:String;
            var _local_5:*;
            try
            {
                _local_2 = false;
                _local_3 = false;
                for (_local_4 in this.history)
                {
                    if (this.history[_local_4].ldr == _arg_1)
                    {
                        _local_3 = true;
                        if (this.history[_local_4].evt)
                        {
                            _local_2 = true;
                        };
                    };
                };
                if (!_local_3)
                {
                    _local_2 = this.isEvent;
                };
                _local_5 = this.rootClass.world;
                if (((_local_2) && (!(_local_5 == null))))
                {
                    trace("[Load] LoaderMC fileLoaded event (error path) -> world");
                    _local_5.mapEventTrigger({
                        "cmd":"fileLoaded",
                        "args":{"loc":"default"}
                    });
                };
            }
            catch(e:Error)
            {
            };
        }

        private function cleanupLoader(_arg_1:Loader):void
        {
            var _local_2:String;
            try
            {
                _arg_1.contentLoaderInfo.removeEventListener(Event.INIT, this.onFileLoadComplete);
                _arg_1.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onFileLoadComplete);
                _arg_1.contentLoaderInfo.removeEventListener(ProgressEvent.PROGRESS, this.onFileLoadProgress);
                _arg_1.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, this.onFileLoadError);
                _arg_1.contentLoaderInfo.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onFileLoadSecurityError);
                for (_local_2 in this.history)
                {
                    if (this.history[_local_2].ldr == _arg_1)
                    {
                        delete this.history[_local_2];
                        break;
                    };
                };
            }
            catch(e:Error)
            {
            };
            this.mcDest = null;
            try
            {
                MovieClip(parent).removeChild(this);
            }
            catch(e:Error)
            {
            };
        }

        public function closeHistory(_arg_1:MovieClip=null):void
        {
            var _local_2:String;
            var _local_3:Loader;
            for (_local_2 in this.history)
            {
                if (!((!(_arg_1 == null)) && (!(this.history[_local_2].dest == _arg_1))))
                {
                    trace(("[Load] LoaderMC closeHistory killing: " + _local_2));
                    try
                    {
                        this.history[_local_2].ldr.close();
                    }
                    catch(e:Error)
                    {
                    };
                    try
                    {
                        _local_3 = this.history[_local_2].ldr;
                        if (((!(_local_3.content == null)) && (_local_3.content is MovieClip)))
                        {
                            MovieClip(_local_3.content).stop();
                        };
                    }
                    catch(e:Error)
                    {
                    };
                    try
                    {
                        this.history[_local_2].ldr.unloadAndStop(true);
                    }
                    catch(e:Error)
                    {
                    };
                    delete this.history[_local_2];
                };
            };
            if (_arg_1 == null)
            {
                this.history = {};
            };
        }

        private function onCancelClick(_arg_1:MouseEvent):void
        {
            MovieClip(Game.root).logout();
            MovieClip(parent).removeChild(this);
        }


    }
}//package 

