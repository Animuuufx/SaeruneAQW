// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//AvatarMC

package 
{
    import flash.display.MovieClip;
    import flash.display.DisplayObject;
    import flash.display.Shape;
    import __AS3__.vec.Vector;
    import flash.geom.Point;
    import flash.geom.Rectangle;
    import flash.geom.ColorTransform;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.geom.Matrix;
    import flash.display.DisplayObjectContainer;
    import fl.motion.Color;
    import flash.system.ApplicationDomain;
    import flash.display.Loader;
    import flash.utils.getTimer;
    import flash.display.Graphics;
    import flash.display.Bitmap;
    import flash.text.TextField;
    import flash.text.TextFieldAutoSize;
    import flash.text.TextFormat;
    import __AS3__.vec.*;

    public class AvatarMC extends MovieClip 
    {

        private static var solidArr:Array;
        private static var solidSpace:DisplayObject;
        private static var solidLen:int = -1;
        private static var solidDirty:Boolean = true;
        private static var solidPad:Number = 4;
        private static var solidTick:Shape;
        private static const solidBox:Vector.<Number> = new Vector.<Number>();
        private static const solidObj:Vector.<DisplayObject> = new Vector.<DisplayObject>();
        private static const solidShd:Vector.<DisplayObject> = new Vector.<DisplayObject>();
        private static const steerOrigin:Point = new Point(0, 0);
        private static const IAF_BODY_PARTS:Array = ["head", "chest", "hip", "idlefoot", "frontfoot", "backfoot", "frontshoulder", "backshoulder", "fronthand", "backhand", "frontthigh", "backthigh", "frontshin", "backshin", "robe", "backrobe"];

        private const MAX_RATIO:Number = 4.6566128752458E-10;
        public var Sounds:MovieClip;
        public var bubble:MovieClip;
        public var cShadow:MovieClip;
        public var fx:MovieClip;
        public var hpBar:MovieClip;
        public var ignore:MovieClip;
        public var mcChar:mcSkel;
        public var pname:MovieClip;
        public var proxy:MovieClip;
        public var shadow:MovieClip;
        private var xDep:*;
        private var yDep:*;
        private var xTar:*;
        private var yTar:Number;
        private var nDuration:*;
        private var nXStep:*;
        private var nYStep:*;
        private var walkSpeed:Number;
        private var op:Point;
        public var tp:Point;
        private var walkTS:Number;
        private var walkD:Number;
        private var walkDist:Number = 0;
        private var walkOn:Boolean = false;
        private var steerOn:Boolean = false;
        private var steerVX:Number = 0;
        private var steerVY:Number = 0;
        private var steerSpd:int = 8;
        private var steerTS:int = 0;
        private var steerStall:int = 0;
        private var steerPetTS:int = 0;
        private var steerArea:Function = null;
        private var headPoint:Point;
        private var cbx:*;
        private var cby:Number;
        private var bLoadingHelm:Boolean = false;
        public var pAV:Avatar;
        public var projClass:Projectile;
        public var spellDur:int = 0;
        public var bBackHair:Boolean = false;
        public var isLoaded:Boolean = false;
        public var STAGE:MovieClip;
        public var world:MovieClip;
        public var px:*;
        public var py:*;
        public var tx:*;
        public var ty:Number;
        public var kv:Killvis = null;
        public var strGender:String;
        public var previousframe:int = -1;
        public var hitboxR:Rectangle;
        private var rootClass:MovieClip;
        private var randNum:Number;
        private var weaponLoad:Boolean = true;
        private var armorLoad:Boolean = true;
        private var classLoad:Boolean = true;
        private var helmLoad:Boolean = true;
        private var hairLoad:Boolean = true;
        private var capeLoad:Boolean = true;
        private var miscLoad:Boolean = true;
        private var testMC:*;
        private var topIndex:int = 0;
        private var hidePausedFrame:int = 0;
        public var isRasterized:Boolean;
        private var rasterWait:int = 0;
        private var rasterArmed:Boolean = false;
        private var rawWepRetries:int = 0;
        public var helmBackHair:Boolean = false;
        private var queueStallTicks:int = 0;
        public var sp:Number = 8;
        public var mvts:Number;
        public var mvtd:Number;

        private var objLinks:Object = {};
        private var heavyAssets:Array = [];
        private var totalTransform:Object = {
            "alphaMultiplier":1,
            "alphaOffset":0,
            "redMultiplier":1,
            "redOffset":0,
            "greenMultiplier":1,
            "greenOffset":0,
            "blueMultiplier":1,
            "blueOffset":0
        };
        private var clampedTransform:ColorTransform = new ColorTransform();
        private var animQueue:Array = [];
        public var spFX:Object = {};
        public var defaultCT:ColorTransform = new ColorTransform();
        public var CT3:ColorTransform = new ColorTransform(1, 1, 1, 1, 0xFF, 0xFF, 0xFF, 0);
        public var CT2:ColorTransform = new ColorTransform(1, 1, 1, 1, 127, 127, 127, 0);
        public var CT1:ColorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 0, 0);
        private const NEGA_MAX_RATIO:Number = -(MAX_RATIO);
        private var r:int = (Math.random() * int.MAX_VALUE);
        private var animEvents:Object = new Object();
        private var mcOrder:Object = new Object();
        public var attackFrames:Array = [];
        private var _spFXQueue:Array = [];

        // Outfit Sets passes its interface instance when creating the preview avatar.
        // Keep the argument optional so normal timeline instances still construct with no arguments.
        public function AvatarMC(_interfaceContext:*=null):void
        {
            addFrameScript(0, this.frame1, 4, this.frame5, 7, this.frame8, 9, this.frame10, 11, this.frame12, 12, this.frame13, 13, this.frame14, 17, this.frame18, 19, this.frame20, 22, this.frame23);
            this.Sounds.visible = false;
            this.ignore.visible = false;
            this.mcChar.addEventListener(MouseEvent.CLICK, this.onClickHandler);
            this.mcChar.buttonMode = true;
            this.mcChar.pvpFlag.mouseEnabled = false;
            this.mcChar.pvpFlag.mouseChildren = false;
            this.pname.mouseChildren = false;
            this.pname.buttonMode = false;
            this.mcChar.mouseChildren = true;
            this.bubble.mouseEnabled = (this.bubble.mouseChildren = false);
            this.shadow.addEventListener(MouseEvent.CLICK, this.onClickHandler);
            this.bubble.visible = false;
            this.bubble.t = "";
            this.pname.ti.text = "";
            this.headPoint = new Point(0, (this.mcChar.head.y - (1.4 * this.mcChar.head.height)));
            this.hideOptionalParts();
        }

        private static function onSolidExit(_arg_1:Event):void
        {
            solidDirty = true;
        }

        private static function solidBuild(_arg_1:Array, _arg_2:DisplayObject):void
        {
            var _local_5:*;
            var _local_6:DisplayObject;
            var _local_7:Rectangle;
            var _local_8:Matrix;
            if (solidTick == null)
            {
                solidTick = new Shape();
                solidTick.addEventListener(Event.EXIT_FRAME, onSolidExit);
            };
            solidArr = _arg_1;
            solidSpace = _arg_2;
            solidLen = _arg_1.length;
            solidDirty = false;
            solidBox.length = 0;
            solidObj.length = 0;
            solidShd.length = 0;
            var _local_3:int;
            while (_local_3 < solidLen)
            {
                _local_5 = _arg_1[_local_3];
                if (!(((_local_5 == null) || (_local_5.shadow == null)) || (_local_5.stage == null)))
                {
                    _local_6 = (_local_5.shadow as DisplayObject);
                    if (_local_6 != null)
                    {
                        _local_7 = _local_6.getBounds(_arg_2);
                        solidBox.push(_local_7.x, _local_7.y, (_local_7.x + _local_7.width), (_local_7.y + _local_7.height));
                        solidObj.push(_local_5);
                        solidShd.push(_local_6);
                    };
                };
                _local_3++;
            };
            var _local_4:Number = NaN;
            try
            {
                _local_8 = _arg_2.transform.concatenatedMatrix;
                if (((_local_8.b == 0) && (_local_8.c == 0)))
                {
                    _local_4 = Math.min(Math.abs(_local_8.a), Math.abs(_local_8.d));
                };
            }
            catch(e:Error)
            {
            };
            solidPad = (((_local_4 > 0.01) && (_local_4 < 100)) ? Math.max(32, (32 / _local_4)) : 4000);
        }

        public static function solidHit(_arg_1:DisplayObject, _arg_2:Array, _arg_3:DisplayObject):Boolean
        {
            var _local_4:int;
            if (((_arg_1 == null) || (_arg_2 == null)))
            {
                return (false);
            };
            if ((((_arg_1.stage == null) || (_arg_3 == null)) || (_arg_3.stage == null)))
            {
                _local_4 = 0;
                while (_local_4 < _arg_2.length)
                {
                    if (!(((_arg_2[_local_4] == null) || (_arg_2[_local_4].shadow == null)) || (_arg_2[_local_4].stage == null)))
                    {
                        if (_arg_1.hitTestObject(_arg_2[_local_4].shadow))
                        {
                            return (true);
                        };
                    };
                    _local_4++;
                };
                return (false);
            };
            if (((((solidDirty) || (!(_arg_2 === solidArr))) || (!(_arg_2.length == solidLen))) || (!(_arg_3 === solidSpace))))
            {
                solidBuild(_arg_2, _arg_3);
            };
            _local_4 = solidObj.length;
            if (_local_4 == 0)
            {
                return (false);
            };
            var _local_5:Rectangle = _arg_1.getBounds(_arg_3);
            var _local_6:Number = solidPad;
            var _local_7:Number = (_local_5.x - _local_6);
            var _local_8:Number = (_local_5.y - _local_6);
            var _local_9:Number = ((_local_5.x + _local_5.width) + _local_6);
            var _local_10:Number = ((_local_5.y + _local_5.height) + _local_6);
            var _local_11:Vector.<Number> = solidBox;
            var _local_12:int;
            var _local_13:int;
            while (_local_13 < _local_4)
            {
                if (!((((_local_11[_local_12] > _local_9) || (_local_11[(_local_12 + 2)] < _local_7)) || (_local_11[(_local_12 + 1)] > _local_10)) || (_local_11[(_local_12 + 3)] < _local_8)))
                {
                    if (solidObj[_local_13].stage != null)
                    {
                        if (_arg_1.hitTestObject(solidShd[_local_13]))
                        {
                            return (true);
                        };
                    };
                };
                _local_13++;
                _local_12 = (_local_12 + 4);
            };
            return (false);
        }


        public function fClose():void
        {
            var _local_1:Boolean;
            if (this.stage != null)
            {
                this.world = MovieClip(stage.getChildAt(0)).world;
            };
            if ((((!(this.world == null)) && (!(this.world.CHARS == null))) && (this.world.CHARS.contains(this))))
            {
                this.world.CHARS.removeChild(this);
            };
            if ((((!(this.world == null)) && (!(this.world.TRASH == null))) && (this.world.TRASH.contains(this))))
            {
                this.world.TRASH.removeChild(this);
            };
            if (this.kv != null)
            {
                try
                {
                    this.kv.cleanup();
                }
                catch(eKV:Error)
                {
                };
                this.kv = null;
            };
            try
            {
                this.derasterizeChar();
            }
            catch(eDRC:Error)
            {
            };
            if (this.pAV != null)
            {
                _local_1 = (((!(this.world == null)) && (this.pAV == this.world.myAvatar)) || ((!(this.pAV == null)) && (this.pAV.isMyAvatar)));
                if (!_local_1)
                {
                    try
                    {
                        this.pAV.unloadPet();
                    }
                    catch(ePT:Error)
                    {
                    };
                    try
                    {
                        this.unloadEquipment();
                    }
                    catch(eEQ:Error)
                    {
                    };
                };
                if (((!(this.world == null)) && (this.pAV == this.world.myAvatar)))
                {
                    this.world.setTarget(null);
                }
                else
                {
                    if (this.pAV != null)
                    {
                        this.pAV.target = null;
                    };
                };
                this.pAV.pMC = null;
                this.pAV = null;
            };
            try
            {
                this.recursiveStop(this);
            }
            catch(eRS:Error)
            {
            };
            if (this.mcChar != null)
            {
                this.mcChar.removeEventListener(MouseEvent.CLICK, this.onClickHandler);
            };
            if (this.pname != null)
            {
                this.pname.removeEventListener(MouseEvent.CLICK, this.onClickHandler);
            };
            if (this.shadow != null)
            {
                this.shadow.removeEventListener(MouseEvent.CLICK, this.onClickHandler);
            };
            this.hideNameCleanup();
            this.removeEventListener(Event.ENTER_FRAME, this.onEnterFrameWalk);
            this.removeEventListener(Event.ENTER_FRAME, this.checkQueue);
            try
            {
                if (getChildByName("HealIconMC") != null)
                {
                    MovieClip(getChildByName("HealIconMC")).fClose();
                };
            }
            catch(e:Error)
            {
            };
            if (this.fx != null)
            {
                while (this.fx.numChildren > 0)
                {
                    this.fx.removeChildAt(0);
                };
            };
            this.clearAnimEvents();
            this.clearSpFXQueue();
            this.spFX = null;
        }

        public function unloadEquipment():void
        {
            var _local_1:DisplayObject;
            if (this.mcChar != null)
            {
                if (this.mcChar.head != null)
                {
                    this.unloadSlot(this.mcChar.head.helm, "helm");
                    this.unloadSlot(this.mcChar.head.hair, "hair");
                    this.unloadSlot(this.mcChar.head.face, "face");
                };
                this.unloadSlot(this.mcChar.weapon, "weapon");
                this.unloadSlot(this.mcChar.weaponOff, "weaponOff");
                this.unloadSlot(this.mcChar.cape, "cape");
                try
                {
                    for each (_local_1 in this.mcChar)
                    {
                        if (((_local_1 is MovieClip) && (!(_local_1 == this.mcChar))))
                        {
                            this.unloadMovieClip(MovieClip(_local_1));
                        };
                    };
                }
                catch(e:Error)
                {
                };
            };
        }

        private function unloadSlot(_arg_1:*, _arg_2:String):void
        {
            var _local_3:DisplayObjectContainer;
            var _local_4:DisplayObject;
            if (_arg_1 != null)
            {
                try
                {
                    if ((_arg_1 is DisplayObjectContainer))
                    {
                        _local_3 = (_arg_1 as DisplayObjectContainer);
                        while (_local_3.numChildren > 0)
                        {
                            _local_4 = _local_3.removeChildAt((_local_3.numChildren - 1));
                            if ((_local_4 is MovieClip))
                            {
                                this.unloadMovieClip(MovieClip(_local_4));
                            };
                        };
                    };
                }
                catch(e:Error)
                {
                };
            };
        }

        private function unloadMovieClip(_arg_1:MovieClip):void
        {
            var _local_2:DisplayObject;
            if (_arg_1 == null)
            {
                return;
            };
            try
            {
                _arg_1.stop();
                while (_arg_1.numChildren > 0)
                {
                    _local_2 = _arg_1.removeChildAt((_arg_1.numChildren - 1));
                    if ((_local_2 is MovieClip))
                    {
                        MovieClip(_local_2).stop();
                    };
                };
                if (this.world != null)
                {
                    this.world.recursiveStop(_arg_1);
                };
            }
            catch(e:Error)
            {
            };
        }

        override public function gotoAndPlay(_arg_1:Object, _arg_2:String=null):void
        {
            this.handleAnimEvent(String(_arg_1));
            super.gotoAndPlay(_arg_1);
        }

        public function pauseHidden():void
        {
            if (((!(this.mcChar == null)) && (this.mcChar.isPlaying)))
            {
                this.mcChar.stop();
                this.hidePausedFrame = this.mcChar.currentFrame;
            };
        }

        public function resumeHidden():void
        {
            if (this.hidePausedFrame > 0)
            {
                if ((((!(this.mcChar == null)) && (!(this.mcChar.isPlaying))) && (this.mcChar.currentFrame == this.hidePausedFrame)))
                {
                    this.mcChar.play();
                };
                this.hidePausedFrame = 0;
            };
        }

        public function disablePNameMouse():void
        {
            mouseEnabled = false;
            this.pname.mouseEnabled = false;
            this.pname.mouseChildren = false;
            this.pname.removeEventListener(MouseEvent.CLICK, this.onClickHandler);
        }

        public function hasLabel(_arg_1:String):Boolean
        {
            var _local_2:Array = this.mcChar.currentLabels;
            var _local_3:int;
            while (_local_3 < _local_2.length)
            {
                if (_local_2[_local_3].name == _arg_1)
                {
                    return (true);
                };
                _local_3++;
            };
            return (false);
        }

        private function recursiveStop(_arg_1:MovieClip):void
        {
            var _local_3:MovieClip;
            var _local_4:int;
            var _local_5:DisplayObject;
            var _local_2:Array = [_arg_1];
            while (_local_2.length > 0)
            {
                _local_3 = _local_2.pop();
                _local_4 = 0;
                while (_local_4 < _local_3.numChildren)
                {
                    _local_5 = _local_3.getChildAt(_local_4);
                    if ((_local_5 is MovieClip))
                    {
                        MovieClip(_local_5).stop();
                        _local_2.push(MovieClip(_local_5));
                    };
                    _local_4++;
                };
            };
        }

        public function showHPBar():void
        {
            this.hpBar.y = (this.pname.y - 3);
            this.hpBar.visible = true;
            this.updateHPBar();
        }

        public function hideHPBar():void
        {
            this.hpBar.visible = false;
        }

        public function updateHPBar():void
        {
            var _local_3:Object;
            var _local_1:MovieClip = (this.hpBar.g as MovieClip);
            var _local_2:MovieClip = (this.hpBar.r as MovieClip);
            if (this.hpBar.visible)
            {
                _local_3 = this.pAV.dataLeaf;
                if (((!(_local_3 == null)) && (!(_local_3.intHP == null))))
                {
                    _local_1.visible = true;
                    _local_1.width = Math.round(((_local_3.intHP / _local_3.intHPMax) * _local_2.width));
                    if (_local_3.intHP < 1)
                    {
                        _local_1.visible = false;
                    };
                };
            };
        }

        /**
         * Update the title displayed above this avatar's name.
         * Saerune's current pname symbol has ti (name) and tg (guild),
         * but does not contain the legacy tt title field.
         */
        public function updateTitleLabel(title:Object):void
        {
            var nameField:TextField;
            var titleField:TextField;
            var titleFormat:TextFormat;
            var colorText:String;
            var colorValue:Number;

            if (this.pname == null)
            {
                return;
            }

            nameField = this.pname.getChildByName("ti") as TextField;
            if (nameField == null)
            {
                return;
            }

            titleField = this.pname.getChildByName("saeruneTitleLabel") as TextField;

            if (title == null || title.Name == null || String(title.Name).length == 0)
            {
                if (titleField != null && titleField.parent != null)
                {
                    titleField.parent.removeChild(titleField);
                }
                return;
            }

            if (titleField == null)
            {
                titleField = new TextField();
                titleField.name = "saeruneTitleLabel";
                titleField.selectable = false;
                titleField.mouseEnabled = false;
                titleField.multiline = false;
                titleField.wordWrap = false;
                titleField.autoSize = TextFieldAutoSize.LEFT;
                titleField.filters = nameField.filters;
                this.pname.addChild(titleField);
            }

            titleField.defaultTextFormat = nameField.getTextFormat();
            titleField.text = String(title.Name);
            titleFormat = nameField.getTextFormat();

            colorText = (title.Color == null) ? "" : String(title.Color);
            if (colorText.charAt(0) == "#")
            {
                colorText = "0x" + colorText.substr(1);
            }
            colorValue = Number(colorText);
            if (isNaN(colorValue) && colorText.length > 0 && colorText.substr(0, 2).toLowerCase() != "0x")
            {
                colorValue = Number("0x" + colorText);
            }
            if (isNaN(colorValue))
            {
                colorValue = 0xFFFFFF;
            }

            titleFormat.color = uint(colorValue);
            titleField.setTextFormat(titleFormat);
            titleField.textColor = uint(colorValue);
            titleField.autoSize = TextFieldAutoSize.LEFT;
            titleField.x = nameField.x + ((nameField.width - titleField.width) / 2);
            titleField.y = nameField.y - titleField.height - 1;
        }

        public function updateName():void
        {
            var _csRoot:* = undefined;
            var uoLeaf:* = this.world.uoTree[this.pAV.pnm];
            if (uoLeaf == null)
            {
                uoLeaf = this.world.uoTree[this.pAV.pnm.toLowerCase()];
            };
            try
            {
                if (uoLeaf.afk)
                {
                    this.pname.ti.text = ("<AFK> " + this.pAV.objData.strUsername);
                }
                else
                {
                    this.pname.ti.text = this.pAV.objData.strUsername;
                };
                if (this.pAV.objData.guild != null)
                {
                    this.pname.tg.text = (("< " + String(this.pAV.objData.guild.Name)) + " >");
                };
                _csRoot = MovieClip(stage.getChildAt(0));
                if (_csRoot.litePreference.data.bComicSans)
                {
                    _csRoot.applyComicSansPname(this.pname, true);
                };
                _csRoot.fixInputHeight(this.pname.ti);
                _csRoot.fixInputHeight(this.pname.tg);
                this.updateTitleLabel(this.pAV.objData.title);
            }
            catch(e:Error)
            {
                trace(("[Avatar] ERR updateName: " + e.message));
            };
        }

        private function hideOptionalParts():void
        {
            var _local_1:* = ["cape", "backhair", "robe", "backrobe", "pvpFlag"];
            var _local_2:* = ["weapon", "weaponOff", "weaponFist", "weaponFistOff", "shield"];
            var _local_3:* = "";
            for (_local_3 in _local_1)
            {
                if (typeof(this.mcChar[_local_1[_local_3]]) != undefined)
                {
                    this.mcChar[_local_1[_local_3]].visible = false;
                };
            };
            for (_local_3 in _local_2)
            {
                if (typeof(this.mcChar[_local_2[_local_3]]) != undefined)
                {
                    this.mcChar[_local_2[_local_3]].visible = false;
                };
            };
        }

        private function onClickHandler(_arg_1:MouseEvent):void
        {
            var _local_3:Object;
            var _local_4:*;
            this.world = (MovieClip(stage.getChildAt(0)).world as MovieClip);
            var _local_2:Avatar = _arg_1.currentTarget.parent.pAV;
            if (((((_local_2 == null) || (_local_2.isCharPage)) || (_local_2.isCameraTool)) || (this.world == null)))
            {
                return;
            };
            if (_arg_1.shiftKey)
            {
                this.world.onWalkClick();
            }
            else
            {
                if (_arg_1.altKey)
                {
                    _local_3 = stage.getObjectsUnderPoint(new Point(_arg_1.stageX, _arg_1.stageY));
                    for (_local_4 in _local_3)
                    {
                        if (((_local_3[_local_4].parent) && (_local_3[_local_4].parent.name == "mcChar")))
                        {
                            this.world.setTarget(_local_3[_local_4].parent.parent.pAV);
                            break;
                        };
                    };
                }
                else
                {
                    if (!_arg_1.ctrlKey)
                    {
                        if (((((!(_local_2 == this.world.myAvatar)) && (this.world.bPvP)) && (!(_local_2.dataLeaf.pvpTeam == this.world.myAvatar.dataLeaf.pvpTeam))) && (_local_2 == this.world.myAvatar.target)))
                        {
                            this.world.approachTarget();
                        }
                        else
                        {
                            if (_local_2 != this.world.myAvatar.target)
                            {
                                this.world.setTarget(_local_2);
                            };
                        };
                    };
                };
            };
        }

        public function loadClass(_arg_1:String, _arg_2:String):void
        {
            if (this.pAV.objData.eqp.co == null)
            {
                this.classLoad = false;
                trace(("[Avatar] loadClass: " + _arg_1));
                this.world.queueLoad({
                    "strFile":((((this.world.rootClass.getFilePath() + "classes/") + this.strGender) + "/") + _arg_1),
                    "callBackA":this.onLoadClassComplete,
                    "callBackB":this.classErrorHandler,
                    "avt":this.pAV,
                    "sES":"ar"
                });
            };
        }

        public function onLoadClassComplete(_arg_1:Event=null):void
        {
            trace(("[Avatar] onLoadClassComplete: " + this.pAV.objData.eqp.ar.sLink));
            this.classLoad = true;
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.pAV.markEquipmentLoaded("ar");
            };
            if (this.pAV.objData.eqp.co == null)
            {
                this.loadArmorPieces(this.pAV.objData.eqp.ar.sLink);
            };
        }

        public function loadMisc(_arg_1:String, _arg_2:String):void
        {
            this.miscLoad = false;
            this.objLinks.mi = _arg_2;
            this.world.queueLoad({
                "strFile":(this.world.rootClass.getFilePath() + _arg_1),
                "callBackA":this.onLoadMiscComplete,
                "callBackB":this.miscErrorHandler,
                "avt":this.pAV,
                "sES":"ac"
            });
        }

        public function onLoadMiscComplete(_arg_1:Event):void
        {
            this.rasterPoke();
            this.miscLoad = true;
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.pAV.markEquipmentLoaded("mi");
            };
            var _local_2:Class = (this.world.getClass(this.objLinks.mi) as Class);
            if (_local_2 != null)
            {
                this.cShadow.visible = true;
                this.cShadow.removeChildAt(0);
                this.cShadow.addChild(new (_local_2)());
                this.cShadow.scaleX = this.mcChar.scaleX;
                this.cShadow.scaleY = this.mcChar.scaleY;
                this.cShadow.mouseEnabled = (this.cShadow.mouseChildren = false);
                this.shadow.alpha = 0;
            }
            else
            {
                this.cShadow.visible = false;
                this.shadow.alpha = 1;
            };
            if (this.world.rootClass.litePreference.data.bDisGround)
            {
                if (((this.pAV.isMyAvatar) && (this.world.rootClass.litePreference.data.dOptions["groundSelf"])))
                {
                    return;
                };
                this.cShadow.visible = false;
                this.shadow.alpha = 1;
            };
            if (((this.world.rootClass.litePreference.data.bHidePlayers) && (!(this.pAV.isMyAvatar))))
            {
                this.cShadow.visible = false;
            };
        }

        public function loadArmor(_arg_1:String, _arg_2:String):void
        {
            this.objLinks.co = _arg_2;
            this.armorLoad = false;
            this.world.queueLoad({
                "strFile":((((this.world.rootClass.getFilePath() + "classes/") + this.strGender) + "/") + _arg_1),
                "callBackA":this.onLoadArmorComplete,
                "callBackB":this.armorErrorHandler,
                "avt":this.pAV,
                "sES":"ar"
            });
        }

        public function onLoadArmorComplete(_arg_1:Event):void
        {
            this.armorLoad = true;
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.pAV.markEquipmentLoaded("co");
            };
            this.clearAnimEvents();
            this.loadArmorPieces(this.objLinks.co);
            if (this.name.indexOf("previewMCB") > -1)
            {
                MovieClip(parent.parent).repositionPreview(MovieClip(this.mcChar));
            };
        }

        public function ioErrorHandler(_arg_1:*):void
        {
            trace(("[Avatar] ERR ioErrorHandler: " + _arg_1));
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.pAV.markAnyEquipmentLoaded();
            };
        }

        private function markSlotFailed(_arg_1:String):void
        {
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.pAV.markEquipmentLoaded(_arg_1);
            };
        }

        public function classErrorHandler(_arg_1:*):void
        {
            this.classLoad = true;
            this.markSlotFailed("ar");
        }

        public function miscErrorHandler(_arg_1:*):void
        {
            this.miscLoad = true;
            this.markSlotFailed("mi");
        }

        public function armorErrorHandler(_arg_1:*):void
        {
            this.armorLoad = true;
            this.markSlotFailed("co");
        }

        public function hairErrorHandler(_arg_1:*):void
        {
            this.hairLoad = true;
            this.markSlotFailed("Hair");
        }

        public function weaponErrorHandler(_arg_1:*):void
        {
            this.weaponLoad = true;
            this.markSlotFailed("Weapon");
        }

        public function weaponOffErrorHandler(_arg_1:*):void
        {
            this.weaponLoad = true;
            this.markSlotFailed("WeaponOff");
            this.markSlotFailed("Weapon");
        }

        public function capeErrorHandler(_arg_1:*):void
        {
            this.capeLoad = true;
            this.markSlotFailed("ba");
        }

        public function helmErrorHandler(_arg_1:*):void
        {
            this.helmLoad = true;
            this.bLoadingHelm = false;
            this.markSlotFailed("he");
        }

        public function loadArmorPieces(_arg_1:String):void
        {
            var _local_2:Class;
            var _local_3:DisplayObject;
            var _local_4:Color;
            trace(("[Avatar] loadArmorPieces: " + _arg_1));
            try
            {
                _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "Head")) as Class);
                if (_local_2 == null)
                {
                    _local_2 = (this.world.getClass(("mcHead" + this.strGender)) as Class);
                };
                if (_local_2 != null)
                {
                    _local_3 = this.mcChar.head.getChildByName("face");
                    if (_local_3 != null)
                    {
                        this.mcChar.head.removeChild(_local_3);
                    };
                    this.testMC = this.mcChar.head.addChildAt(new (_local_2)(), 0);
                    this.testMC.name = "face";
                };
            }
            catch(err:Error)
            {
            };
            if (this.pAV == this.world.myAvatar)
            {
                this.world.rootClass.showPortrait(this.pAV);
            }
            else
            {
                if (this.pAV == this.world.myAvatar.target)
                {
                    this.world.rootClass.showPortraitTarget(this.pAV);
                };
            };
            try
            {
                _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "Chest")) as Class);
                if (_local_2 != null)
                {
                    this.mcChar.chest.removeChildAt(0);
                    this.mcChar.chest.addChild(new (_local_2)());
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "Hip")) as Class);
                if (_local_2 != null)
                {
                    this.mcChar.hip.removeChildAt(0);
                    this.mcChar.hip.addChild(new (_local_2)());
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "FootIdle")) as Class);
                if (_local_2 != null)
                {
                    this.mcChar.idlefoot.removeChildAt(0);
                    this.mcChar.idlefoot.addChild(new (_local_2)());
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "Foot")) as Class);
                if (_local_2 != null)
                {
                    this.mcChar.frontfoot.removeChildAt(0);
                    this.mcChar.frontfoot.addChild(new (_local_2)());
                    this.mcChar.frontfoot.visible = false;
                    this.mcChar.backfoot.removeChildAt(0);
                    this.mcChar.backfoot.addChild(new (_local_2)());
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "Shoulder")) as Class);
                if (_local_2 != null)
                {
                    this.mcChar.frontshoulder.removeChildAt(0);
                    this.mcChar.frontshoulder.addChild(new (_local_2)());
                    this.mcChar.backshoulder.removeChildAt(0);
                    this.mcChar.backshoulder.addChild(new (_local_2)());
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "Hand")) as Class);
                if (_local_2 != null)
                {
                    this.mcChar.fronthand.removeChildAt(0);
                    this.mcChar.fronthand.addChildAt(new (_local_2)(), 0);
                    this.mcChar.backhand.removeChildAt(0);
                    this.mcChar.backhand.addChildAt(new (_local_2)(), 0);
                    _local_4 = new Color();
                    _local_4.brightness = -1;
                    this.mcChar.backhand.getChildAt(0).transform.colorTransform = _local_4;
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "Thigh")) as Class);
                if (_local_2 != null)
                {
                    this.mcChar.frontthigh.removeChildAt(0);
                    this.mcChar.frontthigh.addChild(new (_local_2)());
                    this.mcChar.backthigh.removeChildAt(0);
                    this.mcChar.backthigh.addChild(new (_local_2)());
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "Shin")) as Class);
                if (_local_2 != null)
                {
                    this.mcChar.frontshin.removeChildAt(0);
                    this.mcChar.frontshin.addChild(new (_local_2)());
                    this.mcChar.backshin.removeChildAt(0);
                    this.mcChar.backshin.addChild(new (_local_2)());
                };
            }
            catch(e:Error)
            {
            };
            _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "Robe")) as Class);
            if (_local_2 != null)
            {
                this.mcChar.robe.removeChildAt(0);
                this.mcChar.robe.addChild(new (_local_2)());
                this.mcChar.robe.visible = true;
            }
            else
            {
                this.mcChar.robe.visible = false;
            };
            _local_2 = (this.world.getClass(((_arg_1 + this.strGender) + "RobeBack")) as Class);
            if (_local_2 != null)
            {
                this.mcChar.backrobe.removeChildAt(0);
                this.mcChar.backrobe.addChild(new (_local_2)());
                this.mcChar.backrobe.visible = true;
            }
            else
            {
                this.mcChar.backrobe.visible = false;
            };
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.gotoAndPlay("hold");
            }
            else
            {
                if (!this.isLoaded)
                {
                    this.isLoaded = true;
                    if (((this.pAV.isCharPage) || ((!(this.pAV.dataLeaf == null)) && (this.pAV.dataLeaf.strFrame == this.world.strFrame))))
                    {
                        this.gotoAndPlay("in1");
                        this.handleAfterAvatarLoad();
                    };
                };
            };
        }

        public function rasterizeChar():void
        {
            if (((((this.pAV == null) || (this.pAV.isCameraTool)) || (this.pAV.isCharPage)) || (this.pAV.isMyAvatar)))
            {
                return;
            };
            if (((((this.isRasterized) || (!(this.isLoaded))) || (this.mcChar == null)) || (this.world == null)))
            {
                return;
            };
            if (!this.world.rootClass.cacheOthers())
            {
                return;
            };
            this.rasterWait = 8;
            if (!this.rasterArmed)
            {
                this.rasterArmed = true;
                this.addEventListener(Event.ENTER_FRAME, this.rasterTick, false, 0, true);
            };
        }

        public function rasterPoke():void
        {
            if (this.isRasterized)
            {
                this.derasterizeChar();
            };
            this.rasterizeChar();
        }

        private function rasterTick(_arg_1:Event):void
        {
            if ((((((((this.stage == null) || (this.pAV == null)) || (this.pAV.isMyAvatar)) || (this.mcChar == null)) || (this.world == null)) || (this.isRasterized)) || (!(this.world.rootClass.cacheOthers()))))
            {
                this.rasterArmed = false;
                this.removeEventListener(Event.ENTER_FRAME, this.rasterTick);
                return;
            };
            this.rasterWait--;
            if (this.rasterWait > 0)
            {
                return;
            };
            this.rasterArmed = false;
            this.removeEventListener(Event.ENTER_FRAME, this.rasterTick);
            try
            {
                this.scanColor(this, this.pAV.objData);
            }
            catch(eSC:Error)
            {
            };
            this.mcChar.gotoAndStop(this.restLabel());
            this.world.rootClass.rasterize(this.mcChar);
            try
            {
                if (((!(this.cShadow == null)) && (this.cShadow.visible)))
                {
                    this.world.rootClass.rasterize(this.cShadow);
                };
            }
            catch(eCS:Error)
            {
            };
            this.isRasterized = true;
        }

        public function derasterizeChar():void
        {
            if (!this.isRasterized)
            {
                return;
            };
            this.isRasterized = false;
            if (((this.mcChar == null) || (this.world == null)))
            {
                return;
            };
            try
            {
                this.world.rootClass.derasterize(this.mcChar);
            }
            catch(eDR:Error)
            {
            };
            try
            {
                if (this.cShadow != null)
                {
                    this.world.rootClass.derasterize(this.cShadow);
                };
            }
            catch(eDS:Error)
            {
            };
        }

        private function restLabel():String
        {
            return ((((!(this.pAV == null)) && (!(this.pAV.dataLeaf == null))) && (this.pAV.dataLeaf.intState == 0)) ? "Dead" : "Idle");
        }

        private function frozen():Boolean
        {
            try
            {
                return ((((((!(this.pAV == null)) && (!(this.pAV.isMyAvatar))) && (!(this.pAV.isCharPage))) && (!(this.pAV.isCameraTool))) && (!(this.world == null))) && (this.world.rootClass.crowdOn == true));
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        public function crowdSync():void
        {
            if (((((this.pAV == null) || (this.pAV.isMyAvatar)) || (this.mcChar == null)) || (this.world == null)))
            {
                return;
            };
            if (this.world.rootClass.cacheOthers())
            {
                if (!this.isRasterized)
                {
                    this.rasterizeChar();
                }
                else
                {
                    if (this.frozen())
                    {
                        this.animQueue.length = 0;
                        this.removeEventListener(Event.ENTER_FRAME, this.checkQueue);
                        this.mcChar.gotoAndStop(this.restLabel());
                    };
                };
            }
            else
            {
                if (this.isRasterized)
                {
                    this.derasterizeChar();
                    if (this.restLabel() == "Dead")
                    {
                        this.mcChar.gotoAndStop("Dead");
                    }
                    else
                    {
                        this.mcChar.gotoAndPlay(((this.mcChar.onMove) ? "Walk" : "Idle"));
                    };
                };
            };
        }

        public function handleAfterAvatarLoad():void
        {
            if (((this.pAV.isCameraTool) || (this.pAV.isCharPage)))
            {
                return;
            };
            this.rasterizeChar();
            if (this.world.rootClass.litePreference.data.bHideNames)
            {
                this.hideNameSetup();
            };
            if (((this.world.rootClass.litePreference.data.bHidePlayers) && (!(this.pAV.isMyAvatar))))
            {
                this.mcChar.visible = false;
                this.cShadow.visible = false;
                this.pname.visible = this.world.rootClass.litePreference.data.dOptions["showNames"];
                this.shadow.visible = this.world.rootClass.litePreference.data.dOptions["showShadows"];
            };
        }

        public function hideNameSetup():void
        {
            if (this.world.rootClass.litePreference.data.dOptions["hideSelf"])
            {
                if (this.pAV.isMyAvatar)
                {
                    this.pname.visible = false;
                }
                else
                {
                    this.hideNameCleanup();
                };
                return;
            };
            this.pname.ti.visible = this.world.rootClass.litePreference.data.dOptions["hideGuild"];
            this.pname.tg.visible = false;
            if (!this.mcChar.hasEventListener(MouseEvent.ROLL_OVER))
            {
                this.mcChar.addEventListener(MouseEvent.ROLL_OVER, this.onNameHover, false, 0, true);
                this.mcChar.addEventListener(MouseEvent.ROLL_OUT, this.onNameOut, false, 0, true);
            };
        }

        public function hideNameCleanup():void
        {
            if (((!(this.mcChar == null)) && (this.mcChar.hasEventListener(MouseEvent.ROLL_OVER))))
            {
                this.mcChar.removeEventListener(MouseEvent.ROLL_OVER, this.onNameHover);
                this.mcChar.removeEventListener(MouseEvent.ROLL_OUT, this.onNameOut);
            };
            if (this.pname != null)
            {
                this.pname.visible = true;
                this.pname.ti.visible = true;
                this.pname.tg.visible = this.pname.tg.text;
            };
        }

        public function onNameHover(_arg_1:MouseEvent):void
        {
            if (this.world.rootClass.litePreference.data.dOptions["hideGuild"])
            {
                this.pname.tg.visible = true;
            }
            else
            {
                this.pname.ti.visible = true;
                this.pname.tg.visible = true;
            };
        }

        public function onNameOut(_arg_1:MouseEvent):void
        {
            if (this.world.rootClass.litePreference.data.dOptions["hideGuild"])
            {
                this.pname.tg.visible = false;
            }
            else
            {
                this.pname.ti.visible = false;
                this.pname.tg.visible = false;
            };
        }

        public function loadArmorPiecesFromDomain(strSkinLinkage:String, pLoaderD:ApplicationDomain):void
        {
            var AssetClass:Class;
            var child:DisplayObject;
            var drk:Color;
            trace(("[Avatar] loadArmorPiecesFromDomain: " + strSkinLinkage));
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "Head")) as Class);
                child = this.mcChar.head.getChildByName("face");
                if (child != null)
                {
                    this.mcChar.head.removeChild(child);
                };
                this.testMC = this.mcChar.head.addChildAt(new (AssetClass)(), 0);
                this.testMC.name = "face";
            }
            catch(err:Error)
            {
                try
                {
                    AssetClass = (pLoaderD.getDefinition(("mcHead" + strGender)) as Class);
                    child = mcChar.head.getChildByName("face");
                    if (child != null)
                    {
                        mcChar.head.removeChild(child);
                    };
                    testMC = mcChar.head.addChildAt(new (AssetClass)(), 0);
                    testMC.name = "face";
                }
                catch(e2:Error)
                {
                };
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "Chest")) as Class);
                this.mcChar.chest.removeChildAt(0);
                this.mcChar.chest.addChild(new (AssetClass)());
            }
            catch(e:Error)
            {
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "Hip")) as Class);
                this.mcChar.hip.removeChildAt(0);
                this.mcChar.hip.addChild(new (AssetClass)());
            }
            catch(e:Error)
            {
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "FootIdle")) as Class);
                this.mcChar.idlefoot.removeChildAt(0);
                this.mcChar.idlefoot.addChild(new (AssetClass)());
            }
            catch(e:Error)
            {
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "Foot")) as Class);
                this.mcChar.frontfoot.removeChildAt(0);
                this.mcChar.frontfoot.addChild(new (AssetClass)());
                this.mcChar.frontfoot.visible = false;
                this.mcChar.backfoot.removeChildAt(0);
                this.mcChar.backfoot.addChild(new (AssetClass)());
            }
            catch(e:Error)
            {
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "Shoulder")) as Class);
                this.mcChar.frontshoulder.removeChildAt(0);
                this.mcChar.frontshoulder.addChild(new (AssetClass)());
                this.mcChar.backshoulder.removeChildAt(0);
                this.mcChar.backshoulder.addChild(new (AssetClass)());
            }
            catch(e:Error)
            {
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "Hand")) as Class);
                this.mcChar.fronthand.removeChildAt(0);
                this.mcChar.fronthand.addChildAt(new (AssetClass)(), 0);
                this.mcChar.backhand.removeChildAt(0);
                this.mcChar.backhand.addChildAt(new (AssetClass)(), 0);
                drk = new Color();
                drk.brightness = -1;
                this.mcChar.backhand.getChildAt(0).transform.colorTransform = drk;
            }
            catch(e:Error)
            {
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "Thigh")) as Class);
                this.mcChar.frontthigh.removeChildAt(0);
                this.mcChar.frontthigh.addChild(new (AssetClass)());
                this.mcChar.backthigh.removeChildAt(0);
                this.mcChar.backthigh.addChild(new (AssetClass)());
            }
            catch(e:Error)
            {
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "Shin")) as Class);
                this.mcChar.frontshin.removeChildAt(0);
                this.mcChar.frontshin.addChild(new (AssetClass)());
                this.mcChar.backshin.removeChildAt(0);
                this.mcChar.backshin.addChild(new (AssetClass)());
            }
            catch(e:Error)
            {
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "Robe")) as Class);
                if (AssetClass != null)
                {
                    this.mcChar.robe.removeChildAt(0);
                    this.mcChar.robe.addChild(new (AssetClass)());
                    this.mcChar.robe.visible = true;
                }
                else
                {
                    this.mcChar.robe.visible = false;
                };
            }
            catch(e:Error)
            {
                mcChar.robe.visible = false;
            };
            try
            {
                AssetClass = (pLoaderD.getDefinition(((strSkinLinkage + this.strGender) + "RobeBack")) as Class);
                if (AssetClass != null)
                {
                    this.mcChar.backrobe.removeChildAt(0);
                    this.mcChar.backrobe.addChild(new (AssetClass)());
                    this.mcChar.backrobe.visible = true;
                }
                else
                {
                    this.mcChar.backrobe.visible = false;
                };
            }
            catch(e:Error)
            {
                mcChar.backrobe.visible = false;
            };
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.gotoAndPlay("hold");
            }
            else
            {
                if (!this.isLoaded)
                {
                    this.isLoaded = true;
                    if (((this.pAV.isCharPage) || ((!(this.pAV.dataLeaf == null)) && (this.pAV.dataLeaf.strFrame == this.world.strFrame))))
                    {
                        this.gotoAndPlay("in1");
                        this.handleAfterAvatarLoad();
                    };
                };
            };
        }

        public function loadHair():void
        {
            var _local_1:* = this.pAV.objData.strHairFilename;
            if (((((_local_1 == undefined) || (_local_1 == null)) || (_local_1 == "")) || (_local_1 == "none")))
            {
                this.mcChar.head.hair.visible = false;
                if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
                {
                    this.pAV.markEquipmentLoaded("Hair");
                };
                return;
            };
            this.hairLoad = false;
            this.world.queueLoad({
                "strFile":(this.world.rootClass.getFilePath() + _local_1),
                "callBackA":this.onHairLoadComplete,
                "callBackB":this.hairErrorHandler,
                "avt":this.pAV,
                "sES":"hair"
            });
        }

        public function onHairLoadComplete(e:Event):void
        {
            var AssetClass:Class;
            this.rasterPoke();
            this.hairLoad = true;
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.pAV.markEquipmentLoaded("Hair");
            };
            try
            {
                AssetClass = (this.world.getClass(((this.pAV.objData.strHairName + this.pAV.objData.strGender) + "Hair")) as Class);
                if (AssetClass != null)
                {
                    if (this.mcChar.head.hair.numChildren > 0)
                    {
                        this.mcChar.head.hair.removeChildAt(0);
                    };
                    this.mcChar.head.hair.addChild(new (AssetClass)());
                    this.mcChar.head.hair.visible = true;
                }
                else
                {
                    this.mcChar.head.hair.visible = false;
                };
                AssetClass = (this.world.getClass(((this.pAV.objData.strHairName + this.pAV.objData.strGender) + "HairBack")) as Class);
                if (AssetClass != null)
                {
                    if (((!(this.helmBackHair)) || ((this.helmBackHair) && (!(this.pAV.dataLeaf.showHelm)))))
                    {
                        if (this.mcChar.backhair.numChildren > 0)
                        {
                            this.mcChar.backhair.removeChildAt(0);
                        };
                        this.mcChar.backhair.addChild(new (AssetClass)());
                        this.mcChar.backhair.visible = true;
                    };
                    this.bBackHair = true;
                }
                else
                {
                    this.mcChar.backhair.visible = false;
                    this.bBackHair = false;
                };
                if ((((this.pAV.isMyAvatar) && (!(MovieClip(parent.parent.parent).ui.mcPortrait.visible))) && (!(this.bLoadingHelm))))
                {
                    this.world.rootClass.showPortrait(this.pAV);
                }
                else
                {
                    if (this.pAV == this.world.myAvatar.target)
                    {
                        this.world.rootClass.showPortraitTarget(this.pAV);
                    };
                };
                if ((("he" in this.pAV.objData.eqp) && (!(this.pAV.objData.eqp.he == null))))
                {
                    if (this.pAV.dataLeaf.showHelm)
                    {
                        this.mcChar.head.hair.visible = false;
                        this.mcChar.backhair.visible = this.helmBackHair;
                    }
                    else
                    {
                        this.mcChar.head.hair.visible = true;
                        this.mcChar.backhair.visible = this.bBackHair;
                    };
                };
            }
            catch(e:Error)
            {
                trace(((("[Avatar] ERR onHairLoadComplete: " + pAV.objData.strUsername) + " ") + e.message));
            };
        }

        private function requeueRawWeapon(_arg_1:String, _arg_2:Function, _arg_3:Function):Boolean
        {
            if (((this.rawWepRetries >= 2) || (_arg_1 == null)))
            {
                return (false);
            };
            this.rawWepRetries++;
            this.weaponLoad = false;
            var _local_4:String = (this.world.rootClass.getFilePath() + _arg_1);
            _local_4 = (_local_4 + (((_local_4.indexOf("?") < 0) ? "?r=" : "&r=") + uint((Math.random() * 0xFFFFFF))));
            this.world.queueLoad({
                "strFile":_local_4,
                "callBackA":_arg_2,
                "callBackB":_arg_3,
                "avt":this.pAV,
                "sES":"weapon"
            });
            return (true);
        }

        private function recursivePlay(_arg_1:MovieClip):void
        {
            var _local_3:MovieClip;
            _arg_1.play();
            var _local_2:int;
            while (_local_2 < _arg_1.numChildren)
            {
                _local_3 = (_arg_1.getChildAt(_local_2) as MovieClip);
                if (_local_3 != null)
                {
                    this.recursivePlay(_local_3);
                };
                _local_2++;
            };
        }

        public function loadWeapon(_arg_1:*, _arg_2:*):void
        {
            this.weaponLoad = false;
            this.rawWepRetries = 0;
            this.world.queueLoad({
                "strFile":(this.world.rootClass.getFilePath() + _arg_1),
                "callBackA":this.onLoadWeaponComplete,
                "callBackB":this.weaponErrorHandler,
                "avt":this.pAV,
                "sES":"weapon"
            });
        }

        public function onLoadWeaponComplete(e:Event):void
        {
            var wItem:Object;
            var AssetClass:Class;
            var raw:MovieClip;
            var wEqp:Object;
            this.rasterPoke();
            this.weaponLoad = true;
            wItem = this.pAV.getItemByEquipSlot("Weapon");
            if (this.mcChar.weaponFist.numChildren > 0)
            {
                this.mcChar.weaponFist.removeChildAt(0);
            };
            if (this.mcChar.weaponFistOff.numChildren > 0)
            {
                this.mcChar.weaponFistOff.removeChildAt(0);
            };
            if (this.mcChar.weapon.numChildren > 0)
            {
                this.mcChar.weapon.removeChildAt(0);
            };
            if (this.mcChar.fronthand.numChildren > 1)
            {
                this.mcChar.fronthand.removeChildAt(1);
            };
            if (this.mcChar.backhand.numChildren > 1)
            {
                this.mcChar.backhand.removeChildAt(1);
            };
            try
            {
                AssetClass = (this.world.getClass(this.pAV.objData.eqp.Weapon.sLink) as Class);
                if (((!(wItem == null)) && (wItem.sType == "Gauntlet")))
                {
                    this.mcChar.fronthand.addChildAt(new (AssetClass)(), 1);
                    this.mcChar.fronthand.getChildAt(1).scaleX = 0.8;
                    this.mcChar.fronthand.getChildAt(1).scaleY = 0.8;
                    this.mcChar.fronthand.getChildAt(1).scaleX = (this.mcChar.fronthand.getChildAt(1).scaleX * -1);
                    this.mcChar.backhand.addChildAt(new (AssetClass)(), 1);
                    this.mcChar.backhand.getChildAt(1).scaleX = 0.8;
                    this.mcChar.backhand.getChildAt(1).scaleY = 0.8;
                    this.mcChar.backhand.getChildAt(1).scaleX = (this.mcChar.backhand.getChildAt(1).scaleX * -1);
                    this.mcChar.weapon.mcWeapon = new MovieClip();
                }
                else
                {
                    this.mcChar.weapon.mcWeapon = new (AssetClass)();
                    this.mcChar.weapon.addChild(this.mcChar.weapon.mcWeapon);
                };
            }
            catch(err:Error)
            {
                trace("[Avatar] ERR onLoadWeaponComplete: linkage miss, added raw content");
                if (((wItem == null) || (!(wItem.sType == "Gauntlet"))))
                {
                    raw = null;
                    try
                    {
                        raw = MovieClip(e.target.content);
                    }
                    catch(errRaw:Error)
                    {
                    };
                    if ((((!(raw == null)) && (!(raw.parent == null))) && (!(raw.parent is Loader))))
                    {
                        wEqp = null;
                        try
                        {
                            wEqp = pAV.objData.eqp.Weapon;
                        }
                        catch(eEqp:Error)
                        {
                        };
                        if (((!(wEqp == null)) && (requeueRawWeapon(wEqp.sFile, onLoadWeaponComplete, weaponErrorHandler))))
                        {
                            if (((pAV.isMyAvatar) && (pAV.FirstLoad)))
                            {
                                pAV.markEquipmentLoaded("Weapon");
                            };
                            return;
                        };
                        raw = null;
                    };
                    if (raw != null)
                    {
                        try
                        {
                            recursivePlay(raw);
                            mcChar.weapon.mcWeapon = raw;
                            mcChar.weapon.addChild(raw);
                        }
                        catch(errAdd:Error)
                        {
                        };
                    };
                };
            };
            this.mcChar.weapon.visible = false;
            this.mcChar.weaponOff.visible = false;
            this.mcChar.weaponFist.visible = false;
            this.mcChar.weaponFistOff.visible = false;
            if (((wItem == null) || (!(wItem.sType == "Gauntlet"))))
            {
                this.mcChar.weapon.visible = true;
            };
            var isDualWield:Boolean = ((!(wItem == null)) && (wItem.sType == "Dagger"));
            if (isDualWield)
            {
                if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
                {
                    this.pAV.registerPendingEquipment("WeaponOff");
                };
                this.loadWeaponOff(this.pAV.objData.eqp.Weapon.sFile, this.pAV.objData.eqp.Weapon.sLink);
            };
            if ((((!(isDualWield)) && (this.pAV.isMyAvatar)) && (this.pAV.FirstLoad)))
            {
                this.pAV.markEquipmentLoaded("Weapon");
            };
            if (((((this.world.rootClass.litePreference.data.bDisWepAnim) && (!(wItem == null))) && (!(wItem.ItemID == 4711))) && (!(wItem.ItemID == 31273))))
            {
                if ((((!(this.pAV.isMyAvatar)) && (this.world.rootClass.litePreference.data.dOptions["wepSelf"])) || (!(this.world.rootClass.litePreference.data.dOptions["wepSelf"]))))
                {
                    this.world.rootClass.movieClipStopAll(this.mcChar.weapon);
                };
            };
        }

        public function loadWeaponOff(_arg_1:*, _arg_2:*):void
        {
            this.weaponLoad = false;
            this.world.queueLoad({
                "strFile":(this.world.rootClass.getFilePath() + _arg_1),
                "callBackA":this.onLoadWeaponOffComplete,
                "callBackB":this.weaponOffErrorHandler,
                "avt":this.pAV,
                "sES":"weapon"
            });
        }

        public function onLoadWeaponOffComplete(e:Event):void
        {
            var AssetClass:Class;
            var rawOff:MovieClip;
            var wEqpOff:Object;
            this.rasterPoke();
            this.weaponLoad = true;
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.pAV.markEquipmentLoaded("WeaponOff");
                this.pAV.markEquipmentLoaded("Weapon");
            };
            var wItem:Object = this.pAV.getItemByEquipSlot("Weapon");
            if (this.mcChar.weaponOff.numChildren > 0)
            {
                this.mcChar.weaponOff.removeChildAt(0);
            };
            try
            {
                AssetClass = (this.world.getClass(this.pAV.objData.eqp.Weapon.sLink) as Class);
                this.mcChar.weaponOff.addChild(new (AssetClass)());
            }
            catch(err:Error)
            {
                trace("[Avatar] ERR onLoadWeaponOffComplete: linkage miss, added raw content");
                rawOff = null;
                try
                {
                    rawOff = MovieClip(e.target.content);
                }
                catch(errRaw:Error)
                {
                };
                if ((((!(rawOff == null)) && (!(rawOff.parent == null))) && (!(rawOff.parent is Loader))))
                {
                    wEqpOff = null;
                    try
                    {
                        wEqpOff = pAV.objData.eqp.Weapon;
                    }
                    catch(eEqp2:Error)
                    {
                    };
                    if (((!(wEqpOff == null)) && (requeueRawWeapon(wEqpOff.sFile, onLoadWeaponOffComplete, weaponOffErrorHandler))))
                    {
                        return;
                    };
                    rawOff = null;
                };
                if (rawOff != null)
                {
                    try
                    {
                        recursivePlay(rawOff);
                        mcChar.weaponOff.addChild(rawOff);
                    }
                    catch(errAdd2:Error)
                    {
                    };
                };
            };
            this.mcChar.weaponOff.visible = true;
            if (this.world.rootClass.litePreference.data.bDisWepAnim)
            {
                if ((((!(this.pAV.isMyAvatar)) && (this.world.rootClass.litePreference.data.dOptions["wepSelf"])) || (!(this.world.rootClass.litePreference.data.dOptions["wepSelf"]))))
                {
                    this.world.rootClass.movieClipStopAll(this.mcChar.weaponOff);
                };
            };
        }

        public function loadCape(_arg_1:*, _arg_2:*):void
        {
            this.capeLoad = false;
            this.world.queueLoad({
                "strFile":(this.world.rootClass.getFilePath() + _arg_1),
                "callBackA":this.onLoadCapeComplete,
                "callBackB":this.capeErrorHandler,
                "avt":this.pAV,
                "sES":"cape"
            });
        }

        public function onLoadCapeComplete(e:Event):void
        {
            var AssetClass:Class;
            this.rasterPoke();
            this.capeLoad = true;
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.pAV.markEquipmentLoaded("ba");
            };
            try
            {
                AssetClass = (this.world.getClass(this.pAV.objData.eqp.ba.sLink) as Class);
                this.mcChar.cape.removeChildAt(0);
                this.mcChar.cape.cape = new (AssetClass)();
                this.mcChar.cape.addChild(this.mcChar.cape.cape);
                this.setCloakVisibility(this.pAV.dataLeaf.showCloak);
            }
            catch(e)
            {
                trace(("[Avatar] ERR onLoadCapeComplete: " + e.message));
            };
        }

        public function loadHelm(_arg_1:*, _arg_2:*):void
        {
            this.helmLoad = false;
            this.world.queueLoad({
                "strFile":(this.world.rootClass.getFilePath() + _arg_1),
                "callBackA":this.onLoadHelmComplete,
                "callBackB":this.helmErrorHandler,
                "avt":this.pAV,
                "sES":"helm"
            });
            this.bLoadingHelm = true;
        }

        public function onLoadHelmComplete(_arg_1:Event):void
        {
            this.rasterPoke();
            this.helmLoad = true;
            if (((this.pAV.isMyAvatar) && (this.pAV.FirstLoad)))
            {
                this.pAV.markEquipmentLoaded("he");
            };
            var _local_2:Class = (this.world.getClass(this.pAV.objData.eqp.he.sLink) as Class);
            var _local_3:Class = (this.world.getClass((this.pAV.objData.eqp.he.sLink + "_backhair")) as Class);
            if (_local_2 != null)
            {
                if (this.mcChar.head.helm.numChildren > 0)
                {
                    this.mcChar.head.helm.removeChildAt(0);
                };
                this.mcChar.head.helm.visible = this.pAV.dataLeaf.showHelm;
                this.mcChar.head.hair.visible = (!(this.mcChar.head.helm.visible));
                this.mcChar.backhair.visible = ((this.mcChar.head.hair.visible) && (this.bBackHair));
                if (_local_3 != null)
                {
                    if (this.pAV.dataLeaf.showHelm)
                    {
                        if (this.mcChar.backhair.numChildren > 0)
                        {
                            this.mcChar.backhair.removeChildAt(0);
                        };
                        this.mcChar.backhair.visible = true;
                        this.mcChar.backhair.addChild(new (_local_3)());
                    };
                    this.helmBackHair = true;
                }
                else
                {
                    this.helmBackHair = false;
                };
                this.mcChar.head.helm.addChild(new (_local_2)());
                if (this.pAV == this.world.myAvatar)
                {
                    this.world.rootClass.showPortrait(this.pAV);
                };
                if (this.pAV == this.world.myAvatar.target)
                {
                    this.world.rootClass.showPortraitTarget(this.pAV);
                };
            };
            this.bLoadingHelm = false;
        }

        public function setHelmVisibility(_arg_1:Boolean):void
        {
            if (((!(this.pAV.objData.eqp.he == null)) && (!(this.pAV.objData.eqp.he.sLink == null))))
            {
                if (_arg_1)
                {
                    if (((this.helmBackHair) && (this.bBackHair)))
                    {
                        this.pAV.loadMovieAtES("he", this.pAV.objData.eqp["he"].sFile, this.pAV.objData.eqp["he"].sLink);
                        return;
                    };
                    this.mcChar.head.helm.visible = true;
                    this.mcChar.head.hair.visible = false;
                    this.mcChar.backhair.visible = this.helmBackHair;
                }
                else
                {
                    if (((this.helmBackHair) && (this.bBackHair)))
                    {
                        this.loadHair();
                        return;
                    };
                    this.mcChar.head.helm.visible = false;
                    this.mcChar.head.hair.visible = true;
                    this.mcChar.backhair.visible = this.bBackHair;
                };
                if (this.pAV == this.world.myAvatar)
                {
                    this.world.rootClass.showPortrait(this.pAV);
                };
                if (this.pAV == this.world.myAvatar.target)
                {
                    this.world.rootClass.showPortraitTarget(this.pAV);
                };
            };
        }

        public function setCloakVisibility(_arg_1:Boolean):void
        {
            if (((!(this.pAV.objData.eqp.ba == null)) && (!(this.pAV.objData.eqp.ba.sLink == null))))
            {
                if (this.pAV.isMyAvatar)
                {
                    this.mcChar.cape.visible = _arg_1;
                }
                else
                {
                    if (this.pAV.isCharPage)
                    {
                        this.mcChar.cape.visible = _arg_1;
                    }
                    else
                    {
                        this.mcChar.cape.visible = ((_arg_1) && (!(this.world.hideAllCapes)));
                    };
                };
            };
        }

        public function setColor(_arg_1:MovieClip, _arg_2:String, _arg_3:String, _arg_4:String):void
        {
            var _local_5:Number = Number(this.pAV.objData[("intColor" + _arg_3)]);
            if (((((_arg_1.isColored === true) && (_arg_1.intColor === _local_5)) && (_arg_1.strShade === _arg_4)) && (_arg_1.strLocation === _arg_3)))
            {
                return;
            };
            _arg_1.isColored = true;
            _arg_1.intColor = _local_5;
            _arg_1.strLocation = _arg_3;
            _arg_1.strShade = _arg_4;
            this.changeColor(_arg_1, _local_5, _arg_4);
        }

        public function changeColor(_arg_1:MovieClip, _arg_2:Number, _arg_3:String, _arg_4:String=""):void
        {
            var _local_5:ColorTransform = new ColorTransform();
            if (_arg_4 == "")
            {
                _local_5.color = _arg_2;
            };
            switch (_arg_3.toUpperCase())
            {
                case "LIGHT":
                    _local_5.redOffset = (_local_5.redOffset + 100);
                    _local_5.greenOffset = (_local_5.greenOffset + 100);
                    _local_5.blueOffset = (_local_5.blueOffset + 100);
                    break;
                case "DARK":
                    _local_5.redOffset = (_local_5.redOffset - ((_arg_1.strLocation == "Skin") ? 25 : 50));
                    _local_5.greenOffset = (_local_5.greenOffset - 50);
                    _local_5.blueOffset = (_local_5.blueOffset - 50);
                    break;
                case "DARKER":
                    _local_5.redOffset = (_local_5.redOffset - 125);
                    _local_5.greenOffset = (_local_5.greenOffset - 125);
                    _local_5.blueOffset = (_local_5.blueOffset - 125);
                    break;
            };
            if (_arg_4 == "-")
            {
                _local_5.redOffset = (_local_5.redOffset * -1);
                _local_5.greenOffset = (_local_5.greenOffset * -1);
                _local_5.blueOffset = (_local_5.blueOffset * -1);
            };
            var _local_6:ColorTransform = _arg_1.transform.colorTransform;
            if ((((((_arg_4 == "") || (!(_local_6.redOffset == _local_5.redOffset))) || (!(_local_6.greenOffset == _local_5.greenOffset))) || (!(_local_6.blueOffset == _local_5.blueOffset))) || (!(_local_6.color == _local_5.color))))
            {
                _arg_1.transform.colorTransform = _local_5;
            };
        }

        public function modulateColor(_arg_1:ColorTransform, _arg_2:String):void
        {
            if (this.stage == null)
            {
                return;
            };
            var _local_3:MovieClip = (this.stage.getChildAt(0) as MovieClip);
            if (_arg_2 == "+")
            {
                this.totalTransform.alphaMultiplier = (this.totalTransform.alphaMultiplier + _arg_1.alphaMultiplier);
                this.totalTransform.alphaOffset = (this.totalTransform.alphaOffset + _arg_1.alphaOffset);
                this.totalTransform.redMultiplier = (this.totalTransform.redMultiplier + _arg_1.redMultiplier);
                this.totalTransform.redOffset = (this.totalTransform.redOffset + _arg_1.redOffset);
                this.totalTransform.greenMultiplier = (this.totalTransform.greenMultiplier + _arg_1.greenMultiplier);
                this.totalTransform.greenOffset = (this.totalTransform.greenOffset + _arg_1.greenOffset);
                this.totalTransform.blueMultiplier = (this.totalTransform.blueMultiplier + _arg_1.blueMultiplier);
                this.totalTransform.blueOffset = (this.totalTransform.blueOffset + _arg_1.blueOffset);
            }
            else
            {
                if (_arg_2 == "-")
                {
                    this.totalTransform.alphaMultiplier = (this.totalTransform.alphaMultiplier - _arg_1.alphaMultiplier);
                    this.totalTransform.alphaOffset = (this.totalTransform.alphaOffset - _arg_1.alphaOffset);
                    this.totalTransform.redMultiplier = (this.totalTransform.redMultiplier - _arg_1.redMultiplier);
                    this.totalTransform.redOffset = (this.totalTransform.redOffset - _arg_1.redOffset);
                    this.totalTransform.greenMultiplier = (this.totalTransform.greenMultiplier - _arg_1.greenMultiplier);
                    this.totalTransform.greenOffset = (this.totalTransform.greenOffset - _arg_1.greenOffset);
                    this.totalTransform.blueMultiplier = (this.totalTransform.blueMultiplier - _arg_1.blueMultiplier);
                    this.totalTransform.blueOffset = (this.totalTransform.blueOffset - _arg_1.blueOffset);
                };
            };
            this.clampedTransform.alphaMultiplier = _local_3.clamp(this.totalTransform.alphaMultiplier, -1, 1);
            this.clampedTransform.alphaOffset = _local_3.clamp(this.totalTransform.alphaOffset, -255, 0xFF);
            this.clampedTransform.redMultiplier = _local_3.clamp(this.totalTransform.redMultiplier, -1, 1);
            this.clampedTransform.redOffset = _local_3.clamp(this.totalTransform.redOffset, -255, 0xFF);
            this.clampedTransform.greenMultiplier = _local_3.clamp(this.totalTransform.greenMultiplier, -1, 1);
            this.clampedTransform.greenOffset = _local_3.clamp(this.totalTransform.greenOffset, -255, 0xFF);
            this.clampedTransform.blueMultiplier = _local_3.clamp(this.totalTransform.blueMultiplier, -1, 1);
            this.clampedTransform.blueOffset = _local_3.clamp(this.totalTransform.blueOffset, -255, 0xFF);
            this.transform.colorTransform = this.clampedTransform;
        }

        public function updateColor(_arg_1:Object=null):*
        {
            var _local_5:*;
            var _local_2:* = this.pAV.objData;
            if (_arg_1 != null)
            {
                _local_2 = _arg_1;
            };
            var _local_3:* = MovieClip(stage.getChildAt(0)).ui;
            this.derasterizeChar();
            this.scanColor(this, _local_2);
            if ((((!(this.pAV == null)) && (!(_local_3.mcPortrait.pAV == null))) && (_local_3.mcPortrait.pAV == this.pAV)))
            {
                this.scanColor(_local_3.mcPortrait.mcHead, _local_2);
            };
            if ((((!(this.pAV == null)) && (!(_local_3.mcPortraitTarget.pAV == null))) && (_local_3.mcPortraitTarget.pAV == this.pAV)))
            {
                this.scanColor(_local_3.mcPortraitTarget.mcHead, _local_2);
            };
            this.rasterizeChar();
            if (!this.pAV.isMyAvatar)
            {
                return;
            };
            var _local_4:int = 1;
            while (_local_4 < 6)
            {
                _local_5 = _local_3.mcInterface.actBar.getChildByName(("i" + _local_4));
                if (_local_5 != null)
                {
                    this.scanColor(_local_5, _local_2);
                };
                _local_4++;
            };
        }

        private function scanColor(_arg_1:MovieClip, _arg_2:*):void
        {
            var _local_4:DisplayObject;
            if (("isColored" in _arg_1))
            {
                this.changeColor(_arg_1, Number(_arg_2[("intColor" + _arg_1.strLocation)]), _arg_1.strShade);
            };
            var _local_3:int;
            while (_local_3 < _arg_1.numChildren)
            {
                _local_4 = _arg_1.getChildAt(_local_3);
                if ((_local_4 is MovieClip))
                {
                    this.scanColor(MovieClip(_local_4), _arg_2);
                };
                _local_3++;
            };
        }

        public function queueAnim(_arg_1:String):void
        {
            var _local_4:Array;
            var _local_5:String;
            var _local_6:Object;
            var _local_7:Boolean;
            var _local_8:Array;
            var _local_9:int;
            var _local_10:*;
            var _local_11:Array;
            var _local_12:Array;
            var _local_13:int;
            var _local_14:String;
            var _local_15:*;
            if (this.stage == null)
            {
                return;
            };
            var _local_2:MovieClip = (MovieClip(stage.getChildAt(0)).world as MovieClip);
            if (this.frozen())
            {
                return;
            };
            if ((((this.pAV.isMyAvatar) && (_local_2.rootClass.litePreference.data.bDisSelfMAnim)) && (!(_arg_1 == "Walk"))))
            {
                return;
            };
            if ((((!(this.pAV.isMyAvatar)) && (!(_local_2.showAnimations))) && (!(_arg_1 == "Walk"))))
            {
                return;
            };
            if ((((_arg_1.indexOf("Pet") > -1) && (this.pAV.petMC)) && (!(this.pAV.petMC.stage == null))))
            {
                _local_6 = this.pAV.getItemByEquipSlot("pe");
                if (_arg_1.indexOf(":") > -1)
                {
                    _local_4 = _arg_1.split(":");
                    _arg_1 = _local_4[0];
                    try
                    {
                        if (_local_6 != null)
                        {
                            if (_local_4[1] == "PetAttack")
                            {
                                _local_5 = ["Attack1", "Attack2"][Math.round((Math.random() * 1))];
                                if (this.pAV.petMC.mcChar.currentLabel == "Idle")
                                {
                                    this.pAV.petMC.mcChar.gotoAndPlay(_local_5);
                                };
                            }
                            else
                            {
                                _local_5 = _local_4[1].slice(3);
                                if (this.pAV.petMC.mcChar.currentLabel == "Idle")
                                {
                                    this.pAV.petMC.mcChar.gotoAndPlay(_local_5);
                                };
                            };
                        };
                    }
                    catch(e)
                    {
                    };
                }
                else
                {
                    if (_local_6 != null)
                    {
                        _local_5 = ["Attack1", "Attack2"][Math.round((Math.random() * 1))];
                        _local_7 = false;
                        try
                        {
                            _local_8 = this.pAV.petMC.mcChar.currentLabels;
                            _local_9 = 0;
                            while (_local_9 < _local_8.length)
                            {
                                if (_local_8[_local_9].name == _local_5)
                                {
                                    _local_7 = true;
                                    break;
                                };
                                _local_9++;
                            };
                            if (((_local_7) && (this.pAV.petMC.mcChar.currentLabel == "Idle")))
                            {
                                this.pAV.petMC.mcChar.gotoAndPlay(_local_5);
                            };
                        }
                        catch(e)
                        {
                        };
                        if (((_local_7) || (_arg_1 == "PetAttack")))
                        {
                            return;
                        };
                        _arg_1 = _local_5;
                    }
                    else
                    {
                        if (_arg_1 == "PetAttack")
                        {
                            return;
                        };
                        _arg_1 = ((_arg_1.indexOf("1") > -1) ? "Attack1" : "Attack2");
                    };
                };
            };
            var _local_3:Object = this.pAV.getItemByEquipSlot("Weapon");
            if (((_arg_1 == "Attack1") || (_arg_1 == "Attack2")))
            {
                if (((!(_local_3 == null)) && (!(_local_3.sType == null))))
                {
                    _local_10 = _local_3.sType;
                    if (((_local_3.ItemID == 156) || (_local_3.ItemID == 12583)))
                    {
                        _local_10 = "Unarmed";
                    };
                    _local_11 = null;
                    switch (_local_10)
                    {
                        case "Unarmed":
                            _local_11 = ["UnarmedAttack1", "UnarmedAttack2", "KickAttack", "FlipAttack"];
                            break;
                        case "Polearm":
                            _local_11 = ["PolearmAttack1", "PolearmAttack2"];
                            break;
                        case "Dagger":
                            _local_11 = ["DuelWield/DaggerAttack1", "DuelWield/DaggerAttack2"];
                            break;
                        case "Bow":
                            _local_11 = ["RangedAttack3"];
                            break;
                        case "Whip":
                            _local_11 = ["WhipAttack"];
                            break;
                        case "HandGun":
                            _local_11 = ["GunAttack", "GunAttack2"];
                            break;
                        case "Rifle":
                            _local_11 = ["RifleAttack2"];
                            break;
                        case "Gauntlet":
                            _local_11 = ["UnarmedAttack1", "UnarmedAttack2", "FistweaponAttack1", "FistweaponAttack2"];
                            break;
                    };
                    if (_local_11 != null)
                    {
                        _local_12 = [];
                        _local_13 = 0;
                        while (_local_13 < _local_11.length)
                        {
                            if (this.hasLabel(_local_11[_local_13]))
                            {
                                _local_12.push(_local_11[_local_13]);
                            };
                            _local_13++;
                        };
                        if (_local_12.length > 0)
                        {
                            _arg_1 = _local_12[Math.floor((Math.random() * _local_12.length))];
                        };
                    };
                };
            };
            if (((this.hasLabel(_arg_1)) && (this.pAV.dataLeaf.intState > 0)))
            {
                this.pAV.handleItemAnimation();
                _local_14 = this.mcChar.currentLabel;
                if (((_local_2.combatAnims.indexOf(_arg_1) > -1) && (_local_2.combatAnims.indexOf(_local_14) > -1)))
                {
                    this.animQueue.push(_arg_1);
                    if (this.animQueue.length > 2)
                    {
                        this.animQueue.shift();
                    };
                    this.addEventListener(Event.ENTER_FRAME, this.checkQueue, false, 0, true);
                }
                else
                {
                    this.mcChar.gotoAndPlay(_arg_1);
                    if (this.pAV.dataLeaf.intState == 2)
                    {
                        if (this.pAV.objData.eqp != null)
                        {
                            for (_local_15 in this.pAV.objData.eqp)
                            {
                                this.handleAttack(_local_15);
                            };
                        };
                    };
                };
            };
        }

        private function checkQueue(_arg_1:Event):Boolean
        {
            var _local_5:*;
            var _local_6:*;
            if (this.frozen())
            {
                this.animQueue.length = 0;
                this.removeEventListener(Event.ENTER_FRAME, this.checkQueue);
                return (false);
            };
            if (this.animQueue.length == 0)
            {
                this.queueStallTicks = 0;
                this.removeEventListener(Event.ENTER_FRAME, this.checkQueue);
                return (false);
            };
            if (this.stage == null)
            {
                return (false);
            };
            var _local_2:MovieClip = (MovieClip(stage.getChildAt(0)).world as MovieClip);
            var _local_3:String = this.mcChar.currentLabel;
            var _local_4:int = this.mcChar.emoteLoopFrame();
            if (((_local_2.combatAnims.indexOf(_local_3) > -1) && (this.mcChar.currentFrame > (_local_4 + 4))))
            {
                _local_5 = this.animQueue[0];
                this.queueStallTicks = 0;
                this.mcChar.gotoAndPlay(_local_5);
                if (this.pAV.dataLeaf.intState == 2)
                {
                    if (this.pAV.objData.eqp != null)
                    {
                        for (_local_6 in this.pAV.objData.eqp)
                        {
                            this.handleAttack(_local_6);
                        };
                    };
                };
                this.animQueue.shift();
                return (true);
            };
            if (((!(_arg_1 == null)) && (++this.queueStallTicks > 90)))
            {
                this.animQueue = [];
                this.queueStallTicks = 0;
            };
            return (false);
        }

        public function performAttack(_arg_1:*):void
        {
            var _local_2:int;
            if (!(_arg_1 is MovieClip))
            {
                return;
            };
            _arg_1 = MovieClip(_arg_1);
            while (((_local_2 < 4) && (_arg_1)))
            {
                if (_arg_1.hasOwnProperty("bAttack"))
                {
                    _arg_1.gotoAndPlay("Attack");
                }
                else
                {
                    if (((_arg_1.numChildren > 0) && (_arg_1.getChildAt(0) is MovieClip)))
                    {
                        _arg_1 = MovieClip(_arg_1.getChildAt(0));
                        _local_2++;
                        continue;
                    };
                };
                return;
            };
        }

        public function handleAttack(_arg_1:String):void
        {
            var _local_3:*;
            var _local_5:Array;
            var _local_6:*;
            var _local_7:*;
            var _local_2:Object = this.pAV.getItemByEquipSlot(_arg_1);
            if (_arg_1 == "Weapon")
            {
                if (_local_2.sType == "Gauntlet")
                {
                    _local_5 = [(this.mcChar.fronthand.getChildAt(1) as MovieClip).getChildAt(1), (this.mcChar.backhand.getChildAt(1) as MovieClip).getChildAt(0)];
                    for each (_local_6 in _local_5)
                    {
                        this.performAttack(_local_6);
                    };
                    return;
                };
                if (_local_2.sType == "Dagger")
                {
                    _local_5 = [this.mcChar.weapon.mcWeapon, this.mcChar.weaponOff];
                    if (this.mcChar.weapon.mcWeapon.numChildren > 1)
                    {
                        _local_5 = [(this.mcChar.weapon.mcWeapon as MovieClip).getChildAt(1), (this.mcChar.weaponOff as MovieClip).getChildAt(0)];
                    };
                    for each (_local_6 in _local_5)
                    {
                        this.performAttack(_local_6);
                    };
                    return;
                };
                _local_3 = this.mcChar.weapon.mcWeapon;
                this.performAttack(_local_3);
                return;
            };
            var _local_4:int;
            while (_local_4 < this.attackFrames.length)
            {
                _local_7 = this.attackFrames[_local_4];
                if (!_local_7)
                {
                    this.attackFrames.splice(_local_4, 1);
                    _local_4--;
                }
                else
                {
                    if ((_local_7 is MovieClip))
                    {
                        MovieClip(_local_7).gotoAndPlay("Attack");
                    };
                };
                _local_4++;
            };
        }

        public function clearQueue():void
        {
            this.animQueue = [];
        }

        private function linearTween(_arg_1:*, _arg_2:*, _arg_3:*, _arg_4:*):Number
        {
            return (((_arg_3 * _arg_1) / _arg_4) + _arg_2);
        }

        public function walkTo(toX:int, toY:int, walkSpeed:int):void
        {
            var wasSteer:Boolean;
            var dist:Number;
            var turned:Boolean;
            var dx:Number;
            if (((this.pAV.isMyAvatar) && (this.pAV.isWorldCamera)))
            {
                return;
            };
            var isOK:Boolean = true;
            try
            {
                this.STAGE = MovieClip(parent.parent);
            }
            catch(e:Error)
            {
                isOK = false;
            };
            if (isOK)
            {
                wasSteer = this.steerOn;
                if (this.steerOn)
                {
                    this.steerOff();
                };
                this.op = new Point(this.x, this.y);
                this.tp = new Point(toX, toY);
                if (((!(this.pAV.petMC == null)) && (!(this.pAV.petMC.mcChar == null))))
                {
                    turned = false;
                    if ((this.op.x - this.tp.x) < 0)
                    {
                        if (this.pAV.petMC.mcChar.scaleX < 0)
                        {
                            this.pAV.petMC.turn("right");
                            turned = true;
                        };
                    }
                    else
                    {
                        if (this.pAV.petMC.mcChar.scaleX > 0)
                        {
                            this.pAV.petMC.turn("left");
                            turned = true;
                        };
                    };
                    this.pAV.petMC.walkTo((toX - 20), (toY + 5), (walkSpeed - 3));
                };
                this.walkSpeed = walkSpeed;
                dist = Point.distance(this.op, this.tp);
                this.walkDist = dist;
                this.walkTS = getTimer();
                this.walkD = Math.round((1000 * (dist / (walkSpeed * 22))));
                if (this.walkD > 0)
                {
                    dx = (this.op.x - this.tp.x);
                    if (dx < 0)
                    {
                        this.turn("right");
                    }
                    else
                    {
                        this.turn("left");
                    };
                    if (!this.mcChar.onMove)
                    {
                        this.mcChar.onMove = true;
                        if (((!(this.mcChar.currentLabel == "Walk")) && (!(this.frozen()))))
                        {
                            this.mcChar.gotoAndPlay("Walk");
                        };
                    };
                    this.removeEventListener(Event.ENTER_FRAME, this.onEnterFrameWalk);
                    this.addEventListener(Event.ENTER_FRAME, this.onEnterFrameWalk, false, 0, true);
                    this.walkOn = true;
                }
                else
                {
                    if (wasSteer)
                    {
                        this.stopWalking();
                    };
                };
            };
        }

        private function lerp(_arg_1:*, _arg_2:*, _arg_3:*):Number
        {
            return (_arg_1 + ((_arg_2 - _arg_1) * _arg_3));
        }

        public function calculateNewPxPy():void
        {
            var _local_1:* = MovieClip(stage.getChildAt(0));
            var _local_2:Number = ((_local_1.mtcidNow - this.mvts) / this.mvtd);
            if (_local_2 > 1)
            {
                this.x = this.tx;
                this.y = this.ty;
                this.resetSyncVars();
                return;
            };
            this.x = Math.floor(this.lerp(this.px, this.tx, _local_2));
            this.y = Math.floor(this.lerp(this.py, this.ty, _local_2));
        }

        public function resetSyncVars():void
        {
            this.px = 0;
            this.py = 0;
            this.mvts = 0;
            this.mvtd = 0;
            this.mcChar.onMove = false;
        }

        public function destroyWalkFrame():void
        {
            this.removeEventListener(Event.ENTER_FRAME, this.onEnterFrameWalk);
            this.walkOn = false;
            if (this.steerOn)
            {
                this.steerOff();
            };
            if (((!(this.mcChar == null)) && (this.mcChar.onMove)))
            {
                this.stopWalking();
            };
        }

        private function onEnterFrameWalk(_arg_1:Event):void
        {
            var _local_4:Number;
            var _local_5:Number;
            var _local_6:Array;
            var _local_7:Boolean;
            var _local_8:Number;
            var _local_9:int;
            var _local_10:Boolean;
            var _local_11:Point;
            var _local_12:Rectangle;
            if ((((this.mcChar == null) || (this.pAV == null)) || (stage == null)))
            {
                this.removeEventListener(Event.ENTER_FRAME, this.onEnterFrameWalk);
                this.walkOn = false;
                if (this.mcChar != null)
                {
                    this.mcChar.onMove = false;
                };
                return;
            };
            var _local_2:int = getTimer();
            var _local_3:Number = ((_local_2 - this.walkTS) / this.walkD);
            if (_local_3 > 1)
            {
                _local_3 = 1;
            };
            if (((this.walkDist > 0.5) && (this.mcChar.onMove)))
            {
                _local_4 = this.x;
                _local_5 = this.y;
                this.x = (this.op.x + (_local_3 * (this.tp.x - this.op.x)));
                this.y = (this.op.y + (_local_3 * (this.tp.y - this.op.y)));
                _local_6 = this.STAGE.arrSolid;
                _local_7 = solidHit(this.shadow, _local_6, this.STAGE);
                if (_local_7)
                {
                    _local_8 = this.y;
                    this.y = _local_5;
                    _local_7 = solidHit(this.shadow, _local_6, this.STAGE);
                    if (_local_7)
                    {
                        this.y = _local_8;
                        this.x = _local_4;
                        _local_7 = solidHit(this.shadow, _local_6, this.STAGE);
                        if (_local_7)
                        {
                            this.x = _local_4;
                            this.y = _local_5;
                            this.stopWalking();
                        };
                    };
                };
                if ((((Math.round(_local_4) == Math.round(this.x)) && (Math.round(_local_5) == Math.round(this.y))) && (_local_2 > (this.walkTS + 50))))
                {
                    this.stopWalking();
                };
                if (this.pAV.isMyAvatar)
                {
                    this.checkPadLabels();
                    _local_9 = 0;
                    while (_local_9 < this.STAGE.arrEvent.length)
                    {
                        if (!(((this.STAGE.arrEvent[_local_9] == null) || (this.STAGE.arrEvent[_local_9].shadow == null)) || (this.STAGE.arrEvent[_local_9].stage == null)))
                        {
                            _local_10 = false;
                            this.world = MovieClip(stage.getChildAt(0)).world;
                            if (this.world.bPvP)
                            {
                                _local_11 = this.shadow.localToGlobal(new Point(0, 0));
                                _local_12 = this.STAGE.arrEvent[_local_9].shadow.getBounds(stage);
                                if (_local_12.containsPoint(_local_11))
                                {
                                    _local_10 = true;
                                };
                            }
                            else
                            {
                                if (this.shadow.hitTestObject(this.STAGE.arrEvent[_local_9].shadow))
                                {
                                    _local_10 = true;
                                };
                            };
                            if (_local_10)
                            {
                                if (((!(this.STAGE.arrEvent[_local_9]._entered)) && (MovieClip(this.STAGE.arrEvent[_local_9]).isEvent)))
                                {
                                    this.STAGE.arrEvent[_local_9]._entered = true;
                                    if (this == MovieClip(parent.parent).myAvatar.pMC)
                                    {
                                        this.STAGE.arrEvent[_local_9].dispatchEvent(new Event("enter"));
                                    };
                                };
                            }
                            else
                            {
                                if (this.STAGE.arrEvent[_local_9]._entered)
                                {
                                    this.STAGE.arrEvent[_local_9]._entered = false;
                                };
                            };
                        };
                        _local_9++;
                    };
                };
            }
            else
            {
                this.stopWalking();
            };
        }

        public function simulateTo(_arg_1:int, _arg_2:int, _arg_3:int):Point
        {
            this.STAGE = MovieClip(parent.parent);
            this.xDep = this.x;
            this.yDep = this.y;
            this.xTar = _arg_1;
            this.yTar = _arg_2;
            this.walkSpeed = _arg_3;
            this.nDuration = Math.round((Math.sqrt((Math.pow((this.xTar - this.x), 2) + Math.pow((this.yTar - this.y), 2))) / _arg_3));
            var _local_4:* = new Point();
            if (this.nDuration)
            {
                this.nXStep = 0;
                this.nYStep = 0;
                if (!this.mcChar.onMove)
                {
                    this.mcChar.onMove = true;
                };
                solidDirty = true;
                _local_4 = this.simulateWalkLoop();
                solidDirty = true;
            }
            else
            {
                _local_4 = null;
            };
            this.x = this.xDep;
            this.y = this.yDep;
            this.mcChar.onMove = false;
            return (_local_4);
        }

        private function simulateWalkLoop():Point
        {
            var _local_1:*;
            var _local_2:*;
            var _local_3:Boolean;
            var _local_4:*;
            while ((((this.nXStep <= this.nDuration) || (this.nYStep <= this.nDuration)) && (this.mcChar.onMove)))
            {
                _local_1 = this.x;
                _local_2 = this.y;
                this.x = this.linearTween(this.nXStep, this.xDep, (this.xTar - this.xDep), this.nDuration);
                this.y = this.linearTween(this.nYStep, this.yDep, (this.yTar - this.yDep), this.nDuration);
                _local_3 = solidHit(this.shadow, this.STAGE.arrSolid, this.STAGE);
                if (_local_3)
                {
                    _local_4 = this.y;
                    this.y = _local_2;
                    _local_3 = solidHit(this.shadow, this.STAGE.arrSolid, this.STAGE);
                    if (_local_3)
                    {
                        this.y = _local_4;
                        this.x = _local_1;
                        _local_3 = solidHit(this.shadow, this.STAGE.arrSolid, this.STAGE);
                        if (_local_3)
                        {
                            this.x = _local_1;
                            this.y = _local_2;
                            this.mcChar.onMove = false;
                            this.nDuration = -1;
                            return (new Point(this.x, this.y));
                        };
                        if (this.nYStep <= this.nDuration)
                        {
                            this.nYStep++;
                        };
                    }
                    else
                    {
                        if (this.nXStep <= this.nDuration)
                        {
                            this.nXStep++;
                        };
                    };
                }
                else
                {
                    if (this.nXStep <= this.nDuration)
                    {
                        this.nXStep++;
                    };
                    if (this.nYStep <= this.nDuration)
                    {
                        this.nYStep++;
                    };
                };
                if ((((Math.round(_local_1) == Math.round(this.x)) && (Math.round(_local_2) == Math.round(this.y))) && ((this.nXStep > 1) || (this.nYStep > 1))))
                {
                    this.mcChar.onMove = false;
                    this.nDuration = -1;
                    return (new Point(this.x, this.y));
                };
            };
            this.mcChar.onMove = false;
            this.nDuration = -1;
            return (new Point(this.x, this.y));
        }

        public function stopWalking():void
        {
            this.walkOn = false;
            if (this.steerOn)
            {
                this.steerOff();
            };
            if ((((stage == null) || (this.mcChar == null)) || (this.pAV == null)))
            {
                this.removeEventListener(Event.ENTER_FRAME, this.onEnterFrameWalk);
                if (this.mcChar != null)
                {
                    this.mcChar.onMove = false;
                };
                return;
            };
            this.world = MovieClip(stage.getChildAt(0)).world;
            if (this.mcChar.onMove)
            {
                this.removeEventListener(Event.ENTER_FRAME, this.onEnterFrameWalk);
                if ((((((this.pAV.isMyAvatar) && (!(this.world == null))) && (!(parent == null))) && (!(parent.parent == null))) && (MovieClip(parent.parent).actionReady)))
                {
                    this.world.testAction(this.world.getAutoAttack());
                };
            };
            this.mcChar.onMove = false;
            if (!this.frozen())
            {
                this.mcChar.gotoAndPlay("Idle");
            };
            this.px = 0;
            this.py = 0;
        }

        public function get steering():Boolean
        {
            return (this.steerOn);
        }

        public function get walking():Boolean
        {
            return (this.walkOn);
        }

        public function steer(_arg_1:Number, _arg_2:Number, _arg_3:int, _arg_4:Function=null):void
        {
            if ((((this.pAV == null) || (this.mcChar == null)) || (parent == null)))
            {
                return;
            };
            if (((this.pAV.isMyAvatar) && (this.pAV.isWorldCamera)))
            {
                return;
            };
            var _local_5:MovieClip = (parent.parent as MovieClip);
            if (_local_5 == null)
            {
                return;
            };
            var _local_6:Number = Math.sqrt(((_arg_1 * _arg_1) + (_arg_2 * _arg_2)));
            if (_local_6 < 0.001)
            {
                this.steerStop();
                return;
            };
            this.STAGE = _local_5;
            _arg_1 = (_arg_1 / _local_6);
            _arg_2 = (_arg_2 / _local_6);
            var _local_7:Boolean = (((!(this.steerOn)) || (!(_arg_1 == this.steerVX))) || (!(_arg_2 == this.steerVY)));
            this.steerVX = _arg_1;
            this.steerVY = _arg_2;
            this.steerSpd = ((_arg_3 > 0) ? _arg_3 : 8);
            this.steerArea = _arg_4;
            if (_local_7)
            {
                this.steerFace();
            };
            if (this.steerOn)
            {
                return;
            };
            if (this.walkOn)
            {
                this.walkOn = false;
                this.removeEventListener(Event.ENTER_FRAME, this.onEnterFrameWalk);
            };
            this.steerOn = true;
            this.steerTS = getTimer();
            this.steerStall = 0;
            this.steerPetTS = 0;
            this.steerWalkAnim();
            this.addEventListener(Event.ENTER_FRAME, this.onEnterFrameSteer, false, 0, true);
        }

        public function steerStop():void
        {
            if (!this.steerOn)
            {
                return;
            };
            this.steerOff();
            this.steerPet(0);
            this.stopWalking();
        }

        public function steerAhead(_arg_1:Number):Point
        {
            var _local_2:Point = new Point(Math.round(this.x), Math.round(this.y));
            if ((((!(this.steerOn)) || (this.STAGE == null)) || (this.mcChar == null)))
            {
                return (_local_2);
            };
            var _local_3:Boolean = this.mcChar.onMove;
            var _local_4:Number = ((this.steerSpd * 22) * _arg_1);
            var _local_5:Point;
            while (((_local_5 == null) && (_local_4 >= 4)))
            {
                _local_5 = this.simulateTo(Math.round((this.x + (this.steerVX * _local_4))), Math.round((this.y + (this.steerVY * _local_4))), this.steerSpd);
                if ((((!(_local_5 == null)) && (!(this.steerArea == null))) && (!(this.steerArea(_local_5.x, _local_5.y, this.x, this.y)))))
                {
                    _local_5 = null;
                };
                _local_4 = (_local_4 * 0.5);
            };
            this.mcChar.onMove = _local_3;
            if (_local_5 == null)
            {
                return (_local_2);
            };
            return (new Point(Math.round(_local_5.x), Math.round(_local_5.y)));
        }

        private function steerOff():void
        {
            this.steerOn = false;
            this.steerArea = null;
            this.removeEventListener(Event.ENTER_FRAME, this.onEnterFrameSteer);
        }

        private function steerFace():void
        {
            if (this.steerVX > 0.2)
            {
                this.turn("right");
            }
            else
            {
                if (this.steerVX < -0.2)
                {
                    this.turn("left");
                };
            };
        }

        private function steerWalkAnim():void
        {
            this.mcChar.onMove = true;
            if (this.mcChar.currentLabel != "Walk")
            {
                this.mcChar.gotoAndPlay("Walk");
            };
        }

        private function onEnterFrameSteer(_arg_1:Event):void
        {
            var _local_9:Number;
            if ((((((!(this.steerOn)) || (this.mcChar == null)) || (this.pAV == null)) || (stage == null)) || (this.STAGE == null)))
            {
                this.steerOff();
                if (this.mcChar != null)
                {
                    this.mcChar.onMove = false;
                };
                return;
            };
            var _local_2:int = getTimer();
            var _local_3:int = (_local_2 - this.steerTS);
            this.steerTS = _local_2;
            if (_local_3 <= 0)
            {
                return;
            };
            if (_local_3 > 100)
            {
                _local_3 = 100;
            };
            var _local_4:Number = (((this.steerSpd * 22) * _local_3) / 1000);
            var _local_5:int = int(Math.ceil((_local_4 / 8)));
            var _local_6:Number = (_local_4 / _local_5);
            var _local_7:Number = 0;
            var _local_8:int;
            while (_local_8 < _local_5)
            {
                _local_9 = this.steerStep(_local_6);
                if (_local_9 <= 0) break;
                _local_7 = (_local_7 + _local_9);
                _local_8++;
            };
            if (_local_7 > 0)
            {
                this.steerStall = 0;
                if (!this.mcChar.onMove)
                {
                    this.steerWalkAnim();
                };
                if ((_local_2 - this.steerPetTS) >= 250)
                {
                    this.steerPetTS = _local_2;
                    this.steerPet(0.5);
                };
                if (this.pAV.isMyAvatar)
                {
                    this.checkPadLabels();
                    this.steerEvents();
                };
            }
            else
            {
                this.steerStall = (this.steerStall + _local_3);
                if (((this.steerStall >= 150) && (this.mcChar.onMove)))
                {
                    this.mcChar.onMove = false;
                    if (this.mcChar.currentLabel == "Walk")
                    {
                        this.mcChar.gotoAndPlay("Idle");
                    };
                };
            };
        }

        private function steerStep(_arg_1:Number):Number
        {
            var _local_2:Number = this.x;
            var _local_3:Number = this.y;
            var _local_4:Number = (_local_2 + (this.steerVX * _arg_1));
            var _local_5:Number = (_local_3 + (this.steerVY * _arg_1));
            var _local_6:Number = (_arg_1 * 0.25);
            this.x = _local_4;
            this.y = _local_5;
            if (this.steerFits(_local_2, _local_3))
            {
                return (_arg_1);
            };
            if (Math.abs((_local_4 - _local_2)) >= _local_6)
            {
                this.y = _local_3;
                if (this.steerFits(_local_2, _local_3))
                {
                    return (Math.abs((_local_4 - _local_2)));
                };
            };
            if (Math.abs((_local_5 - _local_3)) >= _local_6)
            {
                this.x = _local_2;
                this.y = _local_5;
                if (this.steerFits(_local_2, _local_3))
                {
                    return (Math.abs((_local_5 - _local_3)));
                };
            };
            this.x = _local_2;
            this.y = _local_3;
            return (0);
        }

        private function steerFits(_arg_1:Number, _arg_2:Number):Boolean
        {
            if (((!(this.steerArea == null)) && (!(this.steerArea(this.x, this.y, _arg_1, _arg_2)))))
            {
                return (false);
            };
            var _local_3:Array = this.STAGE.arrSolid;
            if (_local_3 == null)
            {
                return (true);
            };
            return (!(solidHit(this.shadow, _local_3, this.STAGE)));
        }

        private function steerEvents():void
        {
            var _local_4:*;
            var _local_5:Boolean;
            var _local_6:Point;
            var _local_7:Rectangle;
            if (this.STAGE.arrEvent == null)
            {
                return;
            };
            var _local_1:* = (this.STAGE.bPvP == true);
            var _local_2:Boolean = ((!(this.STAGE.myAvatar == null)) && (this.STAGE.myAvatar.pMC == this));
            var _local_3:int;
            while (_local_3 < this.STAGE.arrEvent.length)
            {
                _local_4 = this.STAGE.arrEvent[_local_3];
                if (!(((_local_4 == null) || (_local_4.shadow == null)) || (_local_4.stage == null)))
                {
                    _local_5 = false;
                    if (_local_1)
                    {
                        _local_6 = this.shadow.localToGlobal(steerOrigin);
                        _local_7 = _local_4.shadow.getBounds(stage);
                        if (_local_7.containsPoint(_local_6))
                        {
                            _local_5 = true;
                        };
                    }
                    else
                    {
                        if (this.shadow.hitTestObject(_local_4.shadow))
                        {
                            _local_5 = true;
                        };
                    };
                    if (_local_5)
                    {
                        if (((!(_local_4._entered)) && (MovieClip(_local_4).isEvent)))
                        {
                            _local_4._entered = true;
                            if (_local_2)
                            {
                                _local_4.dispatchEvent(new Event("enter"));
                                if (((!(this.steerOn)) || (this.STAGE.arrEvent == null)))
                                {
                                    return;
                                };
                            };
                        };
                    }
                    else
                    {
                        if (_local_4._entered)
                        {
                            _local_4._entered = false;
                        };
                    };
                };
                _local_3++;
            };
        }

        private function steerPet(_arg_1:Number):void
        {
            if (((((this.pAV == null) || (this.pAV.petMC == null)) || (this.pAV.petMC.mcChar == null)) || (this.mcChar == null)))
            {
                return;
            };
            var _local_2:PetMC = this.pAV.petMC;
            var _local_3:* = (this.mcChar.scaleX > 0);
            if (_local_3 != (_local_2.mcChar.scaleX > 0))
            {
                _local_2.turn(((_local_3) ? "right" : "left"));
            };
            var _local_4:Point = this.steerAhead(_arg_1);
            _local_2.walkTo((_local_4.x - 20), (_local_4.y + 5), Math.max(1, (this.steerSpd - 3)));
        }

        public function checkPadLabels():*
        {
            var _local_4:*;
            var _local_5:*;
            var _local_1:* = MovieClip(stage.getChildAt(0));
            var _local_2:* = _local_1.ui;
            var _local_3:int;
            while (_local_3 < _local_2.mcPadNames.numChildren)
            {
                _local_4 = MovieClip(_local_2.mcPadNames.getChildAt(_local_3));
                _local_5 = new Point(4, 8);
                _local_5 = _local_4.cnt.localToGlobal(_local_5);
                if (_local_1.distanceO(this, _local_5) < 200)
                {
                    if (!_local_4.isOn)
                    {
                        _local_4.isOn = true;
                        _local_4.gotoAndPlay("in");
                    };
                }
                else
                {
                    if (_local_4.isOn)
                    {
                        _local_4.isOn = false;
                        _local_4.gotoAndPlay("out");
                    };
                };
                _local_3++;
            };
        }

        public function turn(_arg_1:String):void
        {
            if ((((_arg_1 == "right") && (this.mcChar.scaleX < 0)) || ((_arg_1 == "left") && (this.mcChar.scaleX > 0))))
            {
                this.mcChar.scaleX = (this.mcChar.scaleX * -1);
                if (((!(this.pAV.morphMC == null)) && (this.pAV.morphMC.visible)))
                {
                    this.pAV.morphMC.scaleX = (this.pAV.morphMC.scaleX * -1);
                };
            };
        }

        public function scale(_arg_1:Number):void
        {
            if ((this.mcChar.scaleX >= 0))
            {
                this.mcChar.scaleX = _arg_1;
            }
            else
            {
                this.mcChar.scaleX = -(_arg_1);
            };
            this.mcChar.scaleY = _arg_1;
            this.shadow.scaleX = (this.shadow.scaleY = _arg_1);
            this.cShadow.scaleX = (this.cShadow.scaleY = _arg_1);
            var _local_2:Point = this.mcChar.localToGlobal(this.headPoint);
            _local_2 = this.globalToLocal(_local_2);
            this.pname.y = int(_local_2.y);
            this.hpBar.y = (this.pname.y - 3);
            this.bubble.y = int((this.pname.y - this.bubble.height));
            this.ignore.y = int(((this.pname.y - this.ignore.height) - 2));
            this.drawHitBox();
        }

        public function endAction():void
        {
            var dx:Number;
            var s:String;
            var wItem:Object;
            var sType:* = undefined;
            if (((this.mcChar == null) || (this.frozen())))
            {
                return;
            };
            if (this.pAV == null)
            {
                this.mcChar.stop();
                return;
            };
            var tChar:* = null;
            if (((!(this.pAV.target == null)) && (!(this.pAV.target.pMC == null))))
            {
                tChar = this.pAV.target.pMC.mcChar;
            };
            try
            {
                if (((((((tChar == null) && (!(this.pAV.target == null))) && (!(this.pAV.target.dataLeaf == null))) && (this.pAV.target.dataLeaf.intState == 0)) && (!(this.world == null))) && (this.pAV == this.world.myAvatar)))
                {
                    this.world.setTarget(null);
                };
                if (!this.checkQueue(null))
                {
                    if (this.mcChar.onMove)
                    {
                        this.mcChar.gotoAndPlay("Walk");
                        if (this.steerOn)
                        {
                            this.steerFace();
                        }
                        else
                        {
                            dx = (this.x - this.xTar);
                            if ((dx < 0))
                            {
                                this.turn("right");
                            }
                            else
                            {
                                this.turn("left");
                            };
                        };
                    }
                    else
                    {
                        if (((tChar == null) || ((!(tChar == null)) && ((((tChar.currentLabel == "Die") || (tChar.currentLabel == "Feign")) || (tChar.currentLabel == "Dead")) || ((this.pAV.target.npcType == "player") && ((!("pvpTeam" in this.pAV.dataLeaf)) || (this.pAV.dataLeaf.pvpTeam == this.pAV.target.dataLeaf.pvpTeam)))))))
                        {
                            if (this.mcChar.currentLabel != "Jump")
                            {
                                this.mcChar.gotoAndPlay("Idle");
                            };
                            if (tChar != null)
                            {
                                if (this.pAV.target.dataLeaf.intState == 0)
                                {
                                    if (this.pAV == this.world.myAvatar)
                                    {
                                        this.world.setTarget(null);
                                    };
                                };
                            };
                        }
                        else
                        {
                            s = "Fight";
                            wItem = this.pAV.getItemByEquipSlot("Weapon");
                            if (((!(wItem == null)) && (!(wItem.sType == null))))
                            {
                                sType = wItem.sType;
                                if (wItem.ItemID == 156)
                                {
                                    sType = "Unarmed";
                                };
                                switch (sType)
                                {
                                    case "Bow":
                                        s = "RangedFight";
                                        break;
                                    case "Rifle":
                                        s = "RifleFight";
                                        break;
                                    case "Gauntlet":
                                        s = "UnarmedFight";
                                        break;
                                    case "Unarmed":
                                        s = "UnarmedFight";
                                        break;
                                    case "Polearm":
                                        s = "PolearmFight";
                                        break;
                                    case "Dagger":
                                        s = "DuelWield/DaggerFight";
                                        break;
                                };
                            };
                            this.mcChar.gotoAndPlay(s);
                        };
                    };
                };
            }
            catch(eEnd:Error)
            {
                try
                {
                    this.mcChar.gotoAndPlay("Idle");
                }
                catch(eEnd2:Error)
                {
                };
            };
        }

        private function drawHitBox():void
        {
            this.mcChar.hitbox.graphics.clear();
            var _local_1:int = -30;
            var _local_2:int = 60;
            var _local_3:int = this.mcChar.head.y;
            var _local_4:int = (-(_local_3) * 0.8);
            this.hitboxR = new Rectangle(_local_1, _local_3, _local_2, _local_4);
            var _local_5:Graphics = this.mcChar.hitbox.graphics;
            _local_5.lineStyle(0, 0xFFFFFF, 0);
            _local_5.beginFill(0xAA00FF, 0);
            _local_5.moveTo(_local_1, _local_3);
            _local_5.lineTo((_local_1 + _local_2), _local_3);
            _local_5.lineTo((_local_1 + _local_2), (_local_3 + _local_4));
            _local_5.lineTo(_local_1, (_local_3 + _local_4));
            _local_5.lineTo(_local_1, _local_3);
            _local_5.endFill();
        }

        public function showHealIcon():void
        {
            var _local_1:HealIconMC;
            if (this.rootClass.litePreference.data.bDisHealBubble)
            {
                return;
            };
            if (!getChildByName("HealIconMC"))
            {
                _local_1 = new HealIconMC(this.pAV, this.world);
                _local_1.name = "HealIconMC";
                addChild(_local_1);
            };
        }

        private function randomNumber(_arg_1:Number, _arg_2:Number):Number
        {
            this.randNum = (_arg_1 + (((_arg_2 + 1) - _arg_1) * this.XORandom()));
            return ((this.randNum < _arg_2) ? this.randNum : _arg_2);
        }

        private function XORandom():Number
        {
            this.r = (this.r ^ (this.r << 21));
            this.r = (this.r ^ (this.r >>> 35));
            this.r = (this.r ^ (this.r << 4));
            if (this.r > 0)
            {
                return (this.r * this.MAX_RATIO);
            };
            return (this.r * this.NEGA_MAX_RATIO);
        }

        public function iaF(_arg_1:Object):void
        {
            var _local_2:String;
            var _local_3:MovieClip;
            var _local_4:MovieClip;
            for each (_local_2 in IAF_BODY_PARTS)
            {
                try
                {
                    _local_3 = (this.mcChar[_local_2] as MovieClip);
                    if (((!(_local_3 == null)) && (_local_3.numChildren > 0)))
                    {
                        _local_4 = (_local_3.getChildAt(0) as MovieClip);
                        if (_local_4 != null)
                        {
                            _local_4.iaF(_arg_1);
                        };
                    };
                }
                catch(e:Error)
                {
                };
            };
        }

        public function clearSpFXQueue():void
        {
            this._spFXQueue = [];
        }

        public function canCastSpFX():void
        {
            if (this._spFXQueue.length < 1)
            {
                return;
            };
            this.world.castSpellFX(this.pAV, this.nextSpFX, null, 0);
        }

        public function get nextSpFX():Object
        {
            return (this._spFXQueue.shift());
        }

        public function queueSpFX(_arg_1:Object):void
        {
            if (this.spFX.strl != "")
            {
                this._spFXQueue.push(_arg_1);
            }
            else
            {
                this.spFX = _arg_1;
            };
        }

        public function playSound():void
        {
        }

        public function addAnimationListener(_arg_1:String, _arg_2:Function, _arg_3:Boolean=true):void
        {
            if (this.animEvents[_arg_1] == null)
            {
                this.animEvents[_arg_1] = [];
            };
            if (!this.hasAnimationListener(_arg_1, _arg_2))
            {
                this.animEvents[_arg_1].push(_arg_2);
                this.animEvents[_arg_1].push(_arg_3);
            };
        }

        public function removeAnimationListener(_arg_1:String, _arg_2:Function):void
        {
            if (this.animEvents[_arg_1] == null)
            {
                return;
            };
            var _local_3:uint;
            while (_local_3 < this.animEvents[_arg_1].length)
            {
                if (this.animEvents[_arg_1][_local_3] == _arg_2)
                {
                    this.animEvents[_arg_1].splice(_local_3, 2);
                    return;
                };
                _local_3 = (_local_3 + 2);
            };
        }

        public function hasAnimationListener(_arg_1:String, _arg_2:Function):Boolean
        {
            if (this.animEvents[_arg_1] == null)
            {
                return (false);
            };
            var _local_3:uint;
            while (_local_3 < this.animEvents[_arg_1].length)
            {
                if (this.animEvents[_arg_1][_local_3] == _arg_2)
                {
                    return (true);
                };
                _local_3 = (_local_3 + 2);
            };
            return (false);
        }

        private function handleAnimEvent(_arg_1:String):void
        {
            var _local_2:Function;
            if (this.animEvents[_arg_1] == null)
            {
                return;
            };
            var _local_3:uint;
            while (_local_3 < this.animEvents[_arg_1].length)
            {
                _local_2 = this.animEvents[_arg_1][_local_3];
                (_local_2());
                _local_3 = (_local_3 + 2);
            };
        }

        public function clearAnimEvents():void
        {
            this.animEvents = new Object();
        }

        public function get AnimEvent():Object
        {
            return (this.animEvents);
        }

        public function artLoaded():Boolean
        {
            return (((((((this.weaponLoad) && (this.capeLoad)) && (this.helmLoad)) && (this.armorLoad)) && (this.classLoad)) && (this.hairLoad)) && (this.miscLoad));
        }

        private function disposeAllBitmaps(_arg_1:DisplayObjectContainer):void
        {
            var _local_3:DisplayObject;
            var _local_4:Bitmap;
            var _local_2:int = (_arg_1.numChildren - 1);
            while (_local_2 >= 0)
            {
                _local_3 = _arg_1.getChildAt(_local_2);
                if ((_local_3 is Bitmap))
                {
                    _local_4 = (_local_3 as Bitmap);
                    if (_local_4.bitmapData != null)
                    {
                        _local_4.bitmapData.dispose();
                    };
                }
                else
                {
                    if ((_local_3 is DisplayObjectContainer))
                    {
                        this.disposeAllBitmaps(DisplayObjectContainer(_local_3));
                    };
                };
                _local_2--;
            };
        }

        internal function frame1():*
        {
            this.mcChar.transform.colorTransform = this.CT1;
            this.mcChar.alpha = 0;
            stop();
        }

        internal function frame5():*
        {
            this.mcChar.transform.colorTransform = this.CT1;
            this.mcChar.alpha = 0;
        }

        internal function frame8():*
        {
            stop();
        }

        internal function frame10():*
        {
            this.mcChar.alpha = 0;
        }

        internal function frame12():*
        {
            this.mcChar.transform.colorTransform = this.CT3;
        }

        internal function frame13():*
        {
            this.mcChar.transform.colorTransform = this.CT2;
        }

        internal function frame14():*
        {
            this.mcChar.transform.colorTransform = this.CT1;
        }

        internal function frame18():*
        {
            stop();
        }

        internal function frame20():*
        {
            this.mcChar.transform.colorTransform = this.CT1;
        }

        internal function frame23():*
        {
            stop();
        }


    }
}//package 

