// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.AuraHUD

package liteAssets.draw
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.events.Event;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.events.MouseEvent;
    import flash.geom.*;
    import flash.events.*;
    import flash.utils.*;

    public class AuraHUD extends Sprite 
    {

        private static const PITCH_X:int = 32;
        private static const PITCH_Y:int = 28;
        private static const PER_ROW:int = 4;
        private static const CELL_W:int = 26;
        private static const CELL_H:int = 24;
        private static const TICK_MS:int = 100;
        private static const STALE_MS:int = 10000;

        protected var rootClass:MovieClip;
        private var isTarget:Boolean;
        private var cells:Object = {};
        private var order:Array = [];
        private var leaf:Object;
        private var lastV:int = -1;
        private var dirty:Boolean = true;
        private var lastTick:int = 0;
        private var drag:HudDrag;
        private var hoverCell:AuraCell;
        private var lastTip:String;
        private var lastRows:int = -1;

        public function AuraHUD(r:MovieClip, target:Boolean)
        {
            var ui:MovieClip;
            var idx:int;
            super();
            this.rootClass = r;
            this.isTarget = target;
            name = ((target) ? "targetAuras" : "playerAuras");
            visible = false;
            x = ((target) ? 320 : 130);
            y = ((target) ? 104 : 100);
            try
            {
                ui = r.ui;
                idx = (Math.max(ui.getChildIndex(ui.mcPortrait), ui.getChildIndex(ui.mcPortraitTarget)) + 1);
                ui.addChildAt(this, Math.min(idx, ui.numChildren));
            }
            catch(e:Error)
            {
                r.ui.addChild(this);
            };
            this.drag = new HudDrag(this, r, ((target) ? "posAurasT" : "posAurasP"), {
                "backdrop":true,
                "caption":((target) ? "TARGET" : "YOU"),
                "measure":this.measure,
                "bottom":488
            });
            addEventListener(Event.ENTER_FRAME, this.onTick, false, 0, true);
        }

        private static function escapeHtml(_arg_1:String):String
        {
            return (_arg_1.split("&").join("&amp;").split("<").join("&lt;").split(">").join("&gt;"));
        }


        public function resetPosition():void
        {
            if (this.drag != null)
            {
                this.drag.reset(((this.isTarget) ? 320 : 130), ((this.isTarget) ? 104 : 100));
            };
        }

        public function classChanged():void
        {
            this.dirty = true;
        }

        public function clearMCs():void
        {
            var _local_1:String;
            for (_local_1 in this.cells)
            {
                this.killCell(this.cells[_local_1]);
            };
            this.cells = {};
            this.order = [];
            this.hoverCell = null;
            visible = false;
        }

        public function cleanup():void
        {
            removeEventListener(Event.ENTER_FRAME, this.onTick);
            if (this.drag != null)
            {
                this.drag.detach();
                this.drag = null;
            };
            if (((!(this.hoverCell == null)) && (!(this.rootClass.ui == null))))
            {
                this.rootClass.ui.ToolTip.close();
            };
            this.clearMCs();
            this.leaf = null;
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function subjectLeaf():Object
        {
            var _local_1:* = this.rootClass.world;
            if (((_local_1 == null) || (_local_1.myAvatar == null)))
            {
                return (null);
            };
            if (!this.isTarget)
            {
                return (_local_1.myAvatar.dataLeaf);
            };
            return ((_local_1.myAvatar.target != null) ? _local_1.myAvatar.target.dataLeaf : null);
        }

        private function onTick(_arg_1:Event):void
        {
            var _local_8:AuraCell;
            var _local_2:int = getTimer();
            if ((_local_2 - this.lastTick) < TICK_MS)
            {
                return;
            };
            this.lastTick = _local_2;
            var _local_3:Boolean;
            try
            {
                _local_3 = this.rootClass.litePreference.data.bHideUI;
            }
            catch(eP:Error)
            {
            };
            var _local_4:Object = ((_local_3) ? null : this.subjectLeaf());
            if (_local_4 != this.leaf)
            {
                this.leaf = _local_4;
                this.dirty = true;
            };
            var _local_5:int = ((this.leaf != null) ? int(this.leaf.hudAurasV) : -1);
            if (_local_5 != this.lastV)
            {
                this.lastV = _local_5;
                this.dirty = true;
            };
            var _local_6:Object = ((this.leaf != null) ? this.leaf.hudAuras : null);
            if (this.dirty)
            {
                this.dirty = false;
                this.sync(_local_6);
            };
            if (this.order.length == 0)
            {
                visible = false;
                return;
            };
            visible = true;
            var _local_7:Boolean;
            for each (_local_8 in this.order)
            {
                if (((_local_8.tick(_local_2)) && (_local_2 > (_local_8.h.end + STALE_MS))))
                {
                    delete _local_6[_local_8.nam];
                    _local_7 = true;
                };
            };
            if (_local_7)
            {
                this.leaf.hudAurasV = (int(this.leaf.hudAurasV) + 1);
            };
            if (((!(this.hoverCell == null)) && (this.hoverCell.parent == this)))
            {
                this.showTip(this.hoverCell, _local_2);
            };
        }

        private function sync(_arg_1:Object):void
        {
            var _local_2:String;
            var _local_6:AuraCell;
            var _local_7:AuraCell;
            var _local_3:Array = [];
            for (_local_2 in this.cells)
            {
                if (((_arg_1 == null) || (_arg_1[_local_2] == null)))
                {
                    _local_3.push(_local_2);
                };
            };
            for each (_local_2 in _local_3)
            {
                _local_6 = this.cells[_local_2];
                if (_local_6 == this.hoverCell)
                {
                    this.hoverCell = null;
                    this.rootClass.ui.ToolTip.close();
                };
                this.killCell(_local_6);
                delete this.cells[_local_2];
            };
            this.order.length = 0;
            if (_arg_1 != null)
            {
                for (_local_2 in _arg_1)
                {
                    _local_7 = this.cells[_local_2];
                    if (_local_7 == null)
                    {
                        _local_7 = (this.cells[_local_2] = new AuraCell(this.rootClass, _local_2));
                        _local_7.addEventListener(MouseEvent.ROLL_OVER, this.onCellOver, false, 0, true);
                        _local_7.addEventListener(MouseEvent.ROLL_OUT, this.onCellOut, false, 0, true);
                        addChild(_local_7);
                    };
                    _local_7.bind(_arg_1[_local_2]);
                    this.order.push(_local_7);
                };
            };
            this.order.sortOn("seq", Array.NUMERIC);
            var _local_4:int;
            while (_local_4 < this.order.length)
            {
                this.order[_local_4].x = ((_local_4 % PER_ROW) * PITCH_X);
                this.order[_local_4].y = (int((_local_4 / PER_ROW)) * PITCH_Y);
                _local_4++;
            };
            var _local_5:int = int(int((((this.order.length + PER_ROW) - 1) / PER_ROW)));
            if (this.drag != null)
            {
                if (_local_5 != this.lastRows)
                {
                    this.drag.clamp();
                };
                this.drag.refresh();
            };
            this.lastRows = _local_5;
        }

        private function killCell(_arg_1:AuraCell):void
        {
            _arg_1.removeEventListener(MouseEvent.ROLL_OVER, this.onCellOver);
            _arg_1.removeEventListener(MouseEvent.ROLL_OUT, this.onCellOut);
            _arg_1.dispose();
        }

        private function measure(_arg_1:DisplayObject):Rectangle
        {
            var _local_2:int = this.order.length;
            if (_local_2 == 0)
            {
                return (null);
            };
            var _local_3:int = Math.min(_local_2, PER_ROW);
            var _local_4:int = int(int((((_local_2 + PER_ROW) - 1) / PER_ROW)));
            return (new Rectangle(x, y, (((_local_3 - 1) * PITCH_X) + CELL_W), (((_local_4 - 1) * PITCH_Y) + CELL_H)));
        }

        private function onCellOver(_arg_1:MouseEvent):void
        {
            var _local_2:Boolean;
            try
            {
                _local_2 = this.rootClass.litePreference.data.dOptions["disAuraTips"];
            }
            catch(eO:Error)
            {
            };
            if (_local_2)
            {
                return;
            };
            this.hoverCell = (_arg_1.currentTarget as AuraCell);
            this.lastTip = null;
            this.showTip(this.hoverCell, getTimer());
        }

        private function onCellOut(_arg_1:MouseEvent):void
        {
            if (this.hoverCell == null)
            {
                return;
            };
            this.hoverCell = null;
            this.rootClass.ui.ToolTip.close();
        }

        private function showTip(_arg_1:AuraCell, _arg_2:int):void
        {
            var _local_3:* = ((("<b>" + escapeHtml(_arg_1.nam)) + ((_arg_1.h.n > 1) ? ("  x" + _arg_1.h.n) : "")) + "</b>");
            var _local_4:* = (((!(this.rootClass.world == null)) && (!(this.rootClass.world.auraDescs == null))) ? this.rootClass.world.auraDescs[_arg_1.nam] : null);
            if (((!(_local_4 == null)) && (!(_local_4 == ""))))
            {
                _local_3 = (_local_3 + ("\n" + escapeHtml(String(_local_4))));
            };
            if (_local_3 == this.lastTip)
            {
                return;
            };
            this.lastTip = _local_3;
            this.rootClass.ui.ToolTip.openWith({"str":_local_3});
        }


    }
}//package liteAssets.draw

import flash.display.Sprite;
import flash.geom.ColorTransform;
import flash.display.MovieClip;
import flash.display.DisplayObject;
import flash.display.Bitmap;
import flash.text.TextField;
import flash.text.TextFormat;
import flash.display.BitmapData;
import flash.display.*;
import flash.geom.*;
import flash.text.*;
import liteAssets.draw.*;
import flash.utils.*;
import flash.filters.*;

class AuraCell extends Sprite 
{

    /*private*/ static const SCALE:Number = 0.6;
    /*private*/ static const DIM_CT:ColorTransform = new ColorTransform(0.5, 0.5, 0.5, 1, -50, -50, -50, 0);
    /*private*/ static const STACK_GLOW:Array = [new GlowFilter(0, 5, 0, 0, 5, 5)];

    public var nam:String;
    public var h:Object;
    public var seq:int;
    /*private*/ var rootClass:MovieClip;
    /*private*/ var base:MovieClip;
    /*private*/ var visual:DisplayObject;
    /*private*/ var iconKey:String;
    /*private*/ var dim:Bitmap;
    /*private*/ var sweep:MovieClip;
    /*private*/ var segY:Array;
    /*private*/ var tStk:TextField;
    /*private*/ var lastN:int = -1;
    /*private*/ var lastStep:int = -2;
    /*private*/ var noSweep:Boolean = false;

    public function AuraCell(r:MovieClip, auraName:String)
    {
        var c:Class;
        super();
        this.rootClass = r;
        this.nam = auraName;
        mouseChildren = false;
        try
        {
            c = (getDefinitionByName("ib3") as Class);
            this.base = (new (c)() as MovieClip);
        }
        catch(e:Error)
        {
            base = null;
        };
        if (this.base == null)
        {
            return;
        };
        this.base.width = 42;
        this.base.height = 39;
        this.base.scaleX = (this.base.scaleY = SCALE);
        if (((!(this.base.cnt == null)) && (this.base.cnt.numChildren > 0)))
        {
            this.base.cnt.removeChildAt(0);
        };
        if (this.base.tQty != null)
        {
            this.base.tQty.visible = false;
        };
        addChild(this.base);
        this.tStk = new TextField();
        var fmtStk:TextFormat = MailArt.fmt(12, 0xFFFFFF, true);
        fmtStk.align = "right";
        this.tStk.embedFonts = MailArt.embedded();
        if (this.tStk.embedFonts)
        {
            this.tStk.antiAliasType = AntiAliasType.ADVANCED;
        };
        this.tStk.defaultTextFormat = fmtStk;
        this.tStk.selectable = false;
        this.tStk.mouseEnabled = false;
        this.tStk.filters = STACK_GLOW;
        this.tStk.x = 3.25;
        this.tStk.y = 28.1;
        this.tStk.width = 42.7;
        this.tStk.height = 16.25;
        this.tStk.visible = false;
        this.base.addChild(this.tStk);
    }

    public function bind(_arg_1:Object):void
    {
        this.h = _arg_1;
        this.seq = int(_arg_1.seq);
        if (this.base == null)
        {
            return;
        };
        var _local_2:String = ((_arg_1.icon != null) ? String(_arg_1.icon) : "");
        if (((!(_local_2 == this.iconKey)) || (this.visual == null)))
        {
            this.setIcon(_local_2);
        };
        var _local_3:int = int(_arg_1.n);
        if (_local_3 != this.lastN)
        {
            this.lastN = _local_3;
            this.tStk.visible = (_local_3 > 1);
            this.tStk.text = String(_local_3);
            this.tStk.height = (this.tStk.textHeight + 4);
            this.tStk.y = (44.35 - this.tStk.height);
        };
        this.lastStep = -2;
    }

    /*private*/ function setIcon(k:String):void
    {
        var parts:Array;
        this.iconKey = k;
        this.noSweep = false;
        this.clearSweep();
        if (this.visual != null)
        {
            if ((this.visual is MovieClip))
            {
                MovieClip(this.visual).stop();
            };
            if (this.visual.parent != null)
            {
                this.visual.parent.removeChild(this.visual);
            };
            this.visual = null;
        };
        var link:String = k;
        if (link.indexOf(",") > -1)
        {
            parts = link.split(",");
            link = parts[(parts.length - 1)];
        };
        var c:Class;
        try
        {
            if (((!(link == "")) && (!(link == "undefined"))))
            {
                c = (this.rootClass.world.getClass(link) as Class);
            };
            if (c == null)
            {
                c = (this.rootClass.world.getClass("isp2") as Class);
            };
            if (c != null)
            {
                this.visual = (new (c)() as DisplayObject);
            };
        }
        catch(e:Error)
        {
            visual = null;
        };
        if (((this.visual == null) || (this.base.cnt == null)))
        {
            return;
        };
        if ((this.visual is MovieClip))
        {
            MovieClip(this.visual).stop();
            MovieClip(this.visual).mouseEnabled = (MovieClip(this.visual).mouseChildren = false);
        };
        this.base.cnt.addChild(this.visual);
        if (this.visual.width > this.visual.height)
        {
            this.visual.scaleX = (this.visual.scaleY = (34 / this.visual.width));
        }
        else
        {
            this.visual.scaleX = (this.visual.scaleY = (31 / this.visual.height));
        };
        this.visual.x = ((this.base.bg.width / 2) - (this.visual.width / 2));
        this.visual.y = ((this.base.bg.height / 2) - (this.visual.height / 2));
    }

    /*private*/ function buildSweep():void
    {
        var bmd:BitmapData;
        var seg:MovieClip;
        bmd = new BitmapData(50, 50, true, 0);
        try
        {
            this.base.removeChild(this.tStk);
            bmd.draw(this.base, null, DIM_CT);
        }
        catch(eD:Error)
        {
            bmd.dispose();
            if (tStk.parent == null)
            {
                base.addChild(tStk);
            };
            noSweep = true;
            return;
        };
        this.base.addChild(this.tStk);
        this.dim = new Bitmap(bmd);
        this.base.addChildAt(this.dim, this.base.getChildIndex(this.tStk));
        try
        {
            this.sweep = (new ActMaskReverse() as MovieClip);
        }
        catch(e:Error)
        {
            sweep = null;
        };
        if (this.sweep == null)
        {
            this.noSweep = true;
            this.clearSweep();
            return;
        };
        this.base.addChild(this.sweep);
        this.sweep.x = int(((this.dim.x + (this.dim.width / 2)) - 122));
        this.sweep.y = int(((this.dim.y + (this.dim.height / 2)) - 122));
        this.segY = [];
        var i:int;
        while (i < 4)
        {
            seg = this.sweep[("e" + i)];
            seg.stop();
            this.segY.push(seg.y);
            i = (i + 1);
        };
        this.dim.mask = this.sweep;
    }

    /*private*/ function clearSweep():void
    {
        if (this.dim != null)
        {
            this.dim.mask = null;
            if (this.dim.parent != null)
            {
                this.dim.parent.removeChild(this.dim);
            };
            this.dim.bitmapData.dispose();
            this.dim = null;
        };
        if (this.sweep != null)
        {
            if (this.sweep.parent != null)
            {
                this.sweep.parent.removeChild(this.sweep);
            };
            this.sweep = null;
        };
        this.segY = null;
    }

    public function tick(_arg_1:int):Boolean
    {
        var _local_4:int;
        var _local_5:int;
        var _local_6:int;
        var _local_7:int;
        var _local_8:MovieClip;
        if (((((this.base == null) || (this.h == null)) || (!(this.h.end > 0))) || (!(this.h.dur > 0))))
        {
            if (this.dim != null)
            {
                this.clearSweep();
            };
            return (false);
        };
        if (((this.dim == null) && (!(this.noSweep))))
        {
            this.buildSweep();
        };
        var _local_2:int = (int(this.h.end) - _arg_1);
        var _local_3:Number = (1 - (_local_2 / (Number(this.h.dur) * 1000)));
        if (_local_3 < 0)
        {
            _local_3 = 0;
        };
        if (_local_3 > 0.999)
        {
            _local_3 = 0.999;
        };
        if (this.sweep != null)
        {
            _local_4 = int((_local_3 * 4));
            _local_5 = (int(((_local_3 * 360) % 90)) + 1);
            _local_6 = ((_local_4 * 100) + _local_5);
            if (_local_6 != this.lastStep)
            {
                this.lastStep = _local_6;
                _local_7 = 0;
                while (_local_7 < 4)
                {
                    _local_8 = this.sweep[("e" + _local_7)];
                    if (_local_7 < _local_4)
                    {
                        if (_local_8.currentFrame != 90)
                        {
                            _local_8.gotoAndStop(90);
                        };
                    }
                    else
                    {
                        _local_8.y = this.segY[_local_7];
                        if (_local_7 > _local_4)
                        {
                            _local_8.gotoAndStop(1);
                        };
                    };
                    _local_7++;
                };
                MovieClip(this.sweep[("e" + _local_4)]).gotoAndStop(_local_5);
            };
        };
        return (_local_2 <= 0);
    }

    public function dispose():void
    {
        this.clearSweep();
        if (((!(this.visual == null)) && (this.visual is MovieClip)))
        {
            MovieClip(this.visual).stop();
        };
        while (numChildren > 0)
        {
            removeChildAt(0);
        };
        this.visual = null;
        this.base = null;
        this.h = null;
        this.rootClass = null;
        if (parent != null)
        {
            parent.removeChild(this);
        };
    }


}


