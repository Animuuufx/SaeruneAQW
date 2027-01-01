// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.QtyTouch

package liteAssets.mobile
{
    import flash.utils.Dictionary;
    import flash.display.DisplayObjectContainer;
    import flash.events.Event;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.display.Sprite;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.utils.*;

    public class QtyTouch 
    {

        private static const NAME:String = "__qtyStrip";
        private static const seen:Dictionary = new Dictionary(true);
        private static var stack:DisplayObjectContainer;


        public static function init(_arg_1:Object):void
        {
            if ((((_arg_1 == null) || (_arg_1.ui == null)) || (_arg_1.ui.ModalStack == null)))
            {
                return;
            };
            stack = (_arg_1.ui.ModalStack as DisplayObjectContainer);
            if (stack == null)
            {
                return;
            };
            stack.removeEventListener(Event.ADDED, onAdded);
            stack.addEventListener(Event.ADDED, onAdded);
        }

        private static function onAdded(_arg_1:Event):void
        {
            if (!Mobile.active)
            {
                return;
            };
            var _local_2:DisplayObjectContainer = (_arg_1.target as DisplayObjectContainer);
            if (((_local_2 == null) || (seen[_local_2])))
            {
                return;
            };
            if (!isSelector(_local_2))
            {
                return;
            };
            seen[_local_2] = true;
            patch(_local_2);
        }

        private static function isSelector(_arg_1:Object):Boolean
        {
            try
            {
                return (((((("handle" in _arg_1) && ("bar" in _arg_1)) && ("t1" in _arg_1)) && (_arg_1.handle is DisplayObject)) && (_arg_1.bar is DisplayObject)) && (!(_arg_1.t1 == null)));
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        public static function band(_arg_1:DisplayObject, _arg_2:DisplayObject, _arg_3:Array):Rectangle
        {
            var _local_14:DisplayObject;
            var _local_15:Rectangle;
            var _local_4:DisplayObjectContainer = _arg_1.parent;
            var _local_5:Rectangle = _arg_1.getBounds(_local_4);
            var _local_6:Rectangle = (((!(_arg_2 == null)) && (_arg_2.parent == _local_4)) ? _local_5.union(_arg_2.getBounds(_local_4)) : _local_5);
            var _local_7:int = Mobile.touchPx(9);
            var _local_8:Number = (_local_5.y + (_local_5.height / 2));
            var _local_9:Number = (_local_8 - (_local_7 / 2));
            var _local_10:Number = (_local_8 + (_local_7 / 2));
            var _local_11:Number = (_local_6.x - (_local_7 / 2));
            var _local_12:Number = (_local_6.right + (_local_7 / 2));
            var _local_13:int;
            while (_local_13 < _arg_3.length)
            {
                _local_14 = (_arg_3[_local_13] as DisplayObject);
                if (!(((_local_14 == null) || (!(_local_14.parent == _local_4))) || (!(_local_14.visible))))
                {
                    _local_15 = _local_14.getBounds(_local_4);
                    if (!((_local_15.right <= _local_11) || (_local_15.x >= _local_12)))
                    {
                        if (_local_15.bottom <= _local_6.y)
                        {
                            _local_9 = Math.max(_local_9, ((_local_15.bottom + _local_6.y) / 2));
                        }
                        else
                        {
                            if (_local_15.y >= _local_6.bottom)
                            {
                                _local_10 = Math.min(_local_10, ((_local_15.y + _local_6.bottom) / 2));
                            }
                            else
                            {
                                if (_local_15.right <= _local_6.x)
                                {
                                    _local_11 = Math.max(_local_11, ((_local_15.right + _local_6.x) / 2));
                                }
                                else
                                {
                                    if (_local_15.x >= _local_6.right)
                                    {
                                        _local_12 = Math.min(_local_12, ((_local_15.x + _local_6.right) / 2));
                                    };
                                };
                            };
                        };
                    };
                };
                _local_13++;
            };
            return (new Rectangle(_local_11, _local_9, (_local_12 - _local_11), (_local_10 - _local_9)));
        }

        public static function strip(_arg_1:DisplayObject, _arg_2:Rectangle):Rectangle
        {
            var _local_3:Rectangle = _arg_1.getBounds(_arg_1.parent);
            var _local_4:Number = Math.max(_local_3.x, _arg_2.x);
            return (new Rectangle(_local_4, _arg_2.y, Math.max(0, (Math.min(_local_3.right, _arg_2.right) - _local_4)), _arg_2.height));
        }

        private static function patch(c:Object):void
        {
            var handle:DisplayObject;
            var bar:DisplayObject;
            var par:DisplayObjectContainer;
            handle = (c.handle as DisplayObject);
            bar = (c.bar as DisplayObject);
            par = handle.parent;
            if (((par == null) || (!(bar.parent == par))))
            {
                return;
            };
            var clip:Rectangle = band(bar, handle, [c.t1, (("t2" in c) ? c.t2 : null), (("t3" in c) ? c.t3 : null)]);
            TouchTargets.pad((handle as InteractiveObject), 0, 0, clip);
            if (par.getChildByName(NAME) != null)
            {
                return;
            };
            var r:Rectangle = strip(bar, clip);
            var s:Sprite = new Sprite();
            s.name = NAME;
            s.graphics.beginFill(0, 0);
            s.graphics.drawRect(0, 0, r.width, r.height);
            s.graphics.endFill();
            s.x = r.x;
            s.y = r.y;
            s.addEventListener(MouseEvent.MOUSE_DOWN, function (_arg_1:MouseEvent):void
            {
                var _local_2:Rectangle = handle.getBounds(handle);
                var _local_3:Number = par.globalToLocal(new Point(_arg_1.stageX, _arg_1.stageY)).x;
                var _local_4:Number = bar.x;
                var _local_5:Number = ((bar.x + bar.width) - handle.width);
                handle.x = Math.max(Math.min((_local_3 - (_local_2.x + (_local_2.width / 2))), _local_5), _local_4);
                handle.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_DOWN, false, false, 0, 0, null, false, false, false, true, 0));
            });
            par.addChildAt(s, par.getChildIndex(handle));
        }


    }
}//package liteAssets.mobile

