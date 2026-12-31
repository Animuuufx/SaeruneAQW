// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.TapPick

package liteAssets.mobile
{
    import flash.display.Shape;
    import flash.display.BitmapData;
    import flash.geom.ColorTransform;
    import flash.geom.Matrix;
    import flash.geom.Point;
    import flash.display.DisplayObject;
    import flash.display.Stage;
    import flash.display.InteractiveObject;
    import flash.display.DisplayObjectContainer;
    import flash.display.SimpleButton;
    import flash.display.Sprite;
    import flash.display.Graphics;
    import flash.display.*;
    import flash.geom.*;

    public class TapPick 
    {

        private static const PROP:Shape = new Shape();
        private static const HIT_BMD:BitmapData = new BitmapData(1, 1, true, 0);
        private static const HIT_CT:ColorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 0, 0xFF);
        private static const HIT_M:Matrix = new Matrix();
        private static const probe:Shape = new Shape();
        private static const hot:Point = new Point();
        private static var skipA:DisplayObject;
        private static var skipB:DisplayObject;
        private static var deepPick:Boolean;
        private static var btnOnly:Boolean;


        public static function at(st:Stage, x:Number, y:Number, a:DisplayObject=null, b:DisplayObject=null, deep:Boolean=false):InteractiveObject
        {
            if (st == null)
            {
                return (null);
            };
            hot.x = x;
            hot.y = y;
            skipA = a;
            skipB = b;
            deepPick = deep;
            var r:DisplayObject;
            try
            {
                r = kids(st);
            }
            catch(e:Error)
            {
                r = null;
            };
            skipA = null;
            skipB = null;
            btnOnly = false;
            return (((!(r == null)) && (!(r == PROP))) ? InteractiveObject(r) : st);
        }

        private static function kids(c:DisplayObjectContainer):DisplayObject
        {
            var j:int;
            var mk:DisplayObject;
            var ch:DisplayObject;
            var r:DisplayObject;
            var n:int;
            var masks:Array;
            try
            {
                n = c.numChildren;
                j = 0;
                while (j < n)
                {
                    mk = c.getChildAt(j).mask;
                    if (mk != null)
                    {
                        if (masks == null)
                        {
                            masks = [];
                        };
                        masks.push(mk);
                    };
                    j = (j + 1);
                };
            }
            catch(e:Error)
            {
                return (null);
            };
            var prop:Boolean;
            var i:int = (n - 1);
            while (i >= 0)
            {
                ch = c.getChildAt(i);
                if (!((!(masks == null)) && (masks.indexOf(ch) >= 0)))
                {
                    r = hit(ch);
                    if (r != null)
                    {
                        if (r != PROP)
                        {
                            return (r);
                        };
                        if (((c.mouseEnabled) && (!(ch is InteractiveObject))))
                        {
                            return (PROP);
                        };
                        prop = true;
                    };
                };
                i = (i - 1);
            };
            return ((prop) ? PROP : null);
        }

        private static function hit(_arg_1:DisplayObject):DisplayObject
        {
            var _local_4:DisplayObject;
            var _local_5:SimpleButton;
            var _local_6:InteractiveObject;
            if (((((_arg_1 == null) || (!(_arg_1.visible))) || (_arg_1 == skipA)) || (_arg_1 == skipB)))
            {
                return (null);
            };
            var _local_2:DisplayObject = _arg_1.mask;
            if (((!(_local_2 == null)) && (!(_local_2.hitTestPoint(hot.x, hot.y, true)))))
            {
                return (null);
            };
            var _local_3:DisplayObjectContainer = (_arg_1 as DisplayObjectContainer);
            if (_local_3 == null)
            {
                _local_5 = (_arg_1 as SimpleButton);
                if (((_local_5 != null) ? (!(hitButton(_local_5))) : ((btnOnly) || (!(_arg_1.hitTestPoint(hot.x, hot.y, true))))))
                {
                    return (null);
                };
                _local_6 = (_arg_1 as InteractiveObject);
                return (((!(_local_6 == null)) && (_local_6.mouseEnabled)) ? _local_6 : PROP);
            };
            if (btnOnly)
            {
                if (((!(_local_3.scrollRect == null)) && (!(_local_3.hitTestPoint(hot.x, hot.y, false)))))
                {
                    return (null);
                };
                _local_4 = kids(_local_3);
                if (_local_4 == null)
                {
                    return (null);
                };
            }
            else
            {
                if ((((!(_local_3.hitTestPoint(hot.x, hot.y, false))) && (_local_3.width > 0)) && (_local_3.height > 0)))
                {
                    if (((!(deepPick)) || (!(_local_3.scrollRect == null))))
                    {
                        return (null);
                    };
                    btnOnly = true;
                    _local_4 = kids(_local_3);
                    btnOnly = false;
                    if (_local_4 == null)
                    {
                        return (null);
                    };
                }
                else
                {
                    _local_4 = kids(_local_3);
                    if (_local_4 == null)
                    {
                        return (((_local_3.mouseEnabled) && (own(_local_3))) ? _local_3 : null);
                    };
                };
            };
            if (((_local_4 == PROP) || (!(_local_3.mouseChildren))))
            {
                return ((_local_3.mouseEnabled) ? _local_3 : PROP);
            };
            return (_local_4);
        }

        private static function hitButton(b:SimpleButton):Boolean
        {
            var h:DisplayObject = b.hitTestState;
            if (h == null)
            {
                return (false);
            };
            if (h.stage != null)
            {
                return (h.hitTestPoint(hot.x, hot.y, true));
            };
            var m:Matrix = h.transform.matrix;
            if (m == null)
            {
                m = new Matrix();
            };
            m.invert();
            var lp:Point = m.transformPoint(b.globalToLocal(hot));
            if (!h.getBounds(h).containsPoint(lp))
            {
                return (false);
            };
            HIT_M.setTo(1, 0, 0, 1, (0.5 - lp.x), (0.5 - lp.y));
            try
            {
                HIT_BMD.setPixel32(0, 0, 0);
                HIT_BMD.draw(h, HIT_M, HIT_CT);
            }
            catch(e:Error)
            {
                return (true);
            };
            return (!((HIT_BMD.getPixel32(0, 0) >>> 24) == 0));
        }

        private static function own(c:DisplayObjectContainer):Boolean
        {
            var lp:Point;
            var s:Sprite = (c as Sprite);
            if (s == null)
            {
                return (false);
            };
            var pg:Graphics = probe.graphics;
            var r:Boolean;
            try
            {
                pg.copyFrom(s.graphics);
                lp = s.globalToLocal(hot);
                r = probe.hitTestPoint(lp.x, lp.y, true);
            }
            catch(e:Error)
            {
                r = false;
            };
            pg.clear();
            return (r);
        }


    }
}//package liteAssets.mobile

