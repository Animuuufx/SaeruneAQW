// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.BoostIcons

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.geom.Rectangle;
    import flash.display.DisplayObject;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.net.*;
    import flash.utils.*;

    public class BoostIcons extends MovieClip 
    {

        private static const ORDER:Array = ["dmgBoost", "classBoost", "goldBoost", "repBoost", "xpBoost"];
        private static const ART:Object = {
            "dmgBoost":"damageBoost",
            "classBoost":"classBoost",
            "goldBoost":"goldBoost",
            "repBoost":"repBoost",
            "xpBoost":"xpBoost"
        };
        private static const DMG:Object = {
            "dmgall":"All",
            "undead":"Undead",
            "human":"Human",
            "chaos":"Chaos",
            "dragonkin":"Dragonkin",
            "orc":"Orc",
            "drakath":"Drakath",
            "elemental":"Elemental"
        };
        private static const GAP:int = 2;
        private static const GUIDE:String = "https://www.aq.com/lore/Guides/AQWBoosts";

        public var count:int = 0;
        private var game:MovieClip;
        private var tips:Object;

        public function BoostIcons(_arg_1:MovieClip, _arg_2:*, _arg_3:int)
        {
            var _local_5:Rectangle;
            var _local_6:String;
            var _local_7:MovieClip;
            var _local_8:MovieClip;
            super();
            this.game = _arg_1;
            this.tips = parse(_arg_2);
            var _local_4:Number = 0;
            for each (_local_6 in ORDER)
            {
                if (this.tips[_local_6] != null)
                {
                    _local_8 = this.make(ART[_local_6]);
                    if (_local_8 != null)
                    {
                        _local_8.name = _local_6;
                        _local_8.width = _arg_3;
                        _local_8.height = _arg_3;
                        addChild(_local_8);
                        _local_5 = _local_8.getBounds(this);
                        _local_8.x = (_local_8.x + (_local_4 - _local_5.left));
                        _local_8.y = (_local_8.y - _local_5.top);
                        _local_4 = (_local_4 + (_local_5.width + GAP));
                        _local_8.addEventListener(MouseEvent.MOUSE_OVER, this.onOver, false, 0, true);
                        _local_8.addEventListener(MouseEvent.MOUSE_OUT, this.onOut, false, 0, true);
                        this.count++;
                    };
                };
            };
            if (this.count == 0)
            {
                return;
            };
            _local_7 = this.make("btnMoreInfo");
            if (_local_7 == null)
            {
                return;
            };
            addChild(_local_7);
            _local_5 = _local_7.getBounds(this);
            _local_7.x = (_local_7.x + ((_local_4 + 1) - _local_5.left));
            _local_7.y = (_local_7.y + (Math.round(((_arg_3 - _local_5.height) / 2)) - _local_5.top));
            _local_7.addEventListener(MouseEvent.CLICK, this.onMore, false, 0, true);
        }

        public static function parse(_arg_1:*):Object
        {
            var _local_3:String;
            var _local_4:Array;
            var _local_5:String;
            var _local_6:String;
            var _local_2:Object = {};
            if ((((_arg_1 == null) || (_arg_1 is Number)) || (String(_arg_1).indexOf(":") < 0)))
            {
                return (_local_2);
            };
            for each (_local_3 in String(_arg_1).split(","))
            {
                _local_4 = _local_3.split(":");
                if (!((_local_4.length < 2) || (isNaN(Number(_local_4[1])))))
                {
                    _local_5 = String(Math.round(((Number(_local_4[1]) - 1) * 100)));
                    _local_6 = String(_local_4[0]).toLowerCase();
                    if ((_local_6 in DMG))
                    {
                        _local_2.dmgBoost = ((((((_local_2.dmgBoost != null) ? (_local_2.dmgBoost + "\n") : "") + DMG[_local_6]) + " +") + _local_5) + "%");
                    }
                    else
                    {
                        if (_local_6 == "cp")
                        {
                            _local_2.classBoost = (("Class Points +" + _local_5) + "%");
                        }
                        else
                        {
                            if (_local_6 == "gold")
                            {
                                _local_2.goldBoost = (("Gold +" + _local_5) + "%");
                            }
                            else
                            {
                                if (_local_6 == "rep")
                                {
                                    _local_2.repBoost = (("Reputation +" + _local_5) + "%");
                                }
                                else
                                {
                                    if (_local_6 == "exp")
                                    {
                                        _local_2.xpBoost = (("Experience +" + _local_5) + "%");
                                    };
                                };
                            };
                        };
                    };
                };
            };
            return (_local_2);
        }


        private function make(_arg_1:String):MovieClip
        {
            try
            {
                return (new ((getDefinitionByName(_arg_1) as Class))() as MovieClip);
            }
            catch(e:Error)
            {
            };
            return (null);
        }

        private function onOver(_arg_1:MouseEvent):void
        {
            var _local_2:DisplayObject = (_arg_1.currentTarget as DisplayObject);
            if ((((!(_local_2 == null)) && (!(this.game == null))) && (!(this.game.ui == null))))
            {
                this.game.ui.ToolTip.openWith({"str":this.tips[_local_2.name]});
            };
        }

        private function onOut(_arg_1:MouseEvent):void
        {
            if (((!(this.game == null)) && (!(this.game.ui == null))))
            {
                this.game.ui.ToolTip.close();
            };
        }

        private function onMore(_arg_1:MouseEvent):void
        {
            navigateToURL(new URLRequest(GUIDE), "_blank");
        }


    }
}//package liteAssets.draw

