// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.MapTargets

package liteAssets.mobile
{
    import flash.display.MovieClip;
    import flash.display.Stage;
    import flash.display.DisplayObject;
    import flash.display.DisplayObjectContainer;
    import flash.events.Event;
    import flash.display.InteractiveObject;
    import flash.geom.Rectangle;
    import flash.display.SimpleButton;
    import flash.geom.Matrix;
    import flash.display.BitmapData;
    import flash.geom.Point;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.utils.*;

    public class MapTargets 
    {

        private static const WALK_AREA:String = "btnWalkingArea";
        private static const PAD:String = "__touchPad";
        private static const SIZE_MM:Number = 7;
        private static const SIZE_MAX:Number = 64;
        private static const SETTLE_FRAMES:int = 2;
        private static const AGAIN_MS:int = 1500;
        private static var game:MovieClip;
        private static var stage:Stage;
        private static var lastMap:DisplayObject;
        private static var lastFrame:int = -1;
        private static var lastExt:DisplayObject;
        private static var settle:int = -1;
        private static var againAt:int = 0;
        private static var padded:Array = [];


        public static function start(_arg_1:MovieClip):void
        {
            stop();
            if (((_arg_1 == null) || (_arg_1.stage == null)))
            {
                return;
            };
            game = _arg_1;
            stage = _arg_1.stage;
            stage.addEventListener(Event.ENTER_FRAME, onFrame, false, 0, true);
        }

        public static function stop():void
        {
            if (stage != null)
            {
                stage.removeEventListener(Event.ENTER_FRAME, onFrame);
            };
            unpadAll();
            lastMap = null;
            lastFrame = -1;
            lastExt = null;
            settle = -1;
            againAt = 0;
            stage = null;
            game = null;
        }

        private static function onFrame(_arg_1:Event):void
        {
            var _local_5:DisplayObjectContainer;
            if (!Mobile.active)
            {
                return;
            };
            var _local_2:MovieClip;
            var _local_3:DisplayObject;
            try
            {
                _local_2 = (game.world.map as MovieClip);
            }
            catch(err:Error)
            {
            };
            try
            {
                _local_5 = (game.mcExtSWF as DisplayObjectContainer);
                if (((!(_local_5 == null)) && (_local_5.numChildren > 0)))
                {
                    _local_3 = _local_5.getChildAt(0);
                };
            }
            catch(err2:Error)
            {
            };
            var _local_4:int = ((_local_2 != null) ? _local_2.currentFrame : -1);
            if ((((!(_local_2 == lastMap)) || (!(_local_4 == lastFrame))) || (!(_local_3 == lastExt))))
            {
                lastMap = _local_2;
                lastFrame = _local_4;
                lastExt = _local_3;
                settle = SETTLE_FRAMES;
                againAt = 0;
            };
            if (((settle > 0) && (--settle == 0)))
            {
                scan();
                againAt = (getTimer() + AGAIN_MS);
            }
            else
            {
                if (((!(againAt == 0)) && (getTimer() >= againAt)))
                {
                    againAt = 0;
                    scan();
                };
            };
        }

        public static function scan():void
        {
            var o:InteractiveObject;
            var i:int;
            var box:Rectangle;
            var b:Rectangle;
            var mine:Rectangle;
            var ok:Boolean;
            var j:int;
            var theirs:Rectangle;
            unpadAll();
            if ((((game == null) || (stage == null)) || (!(Mobile.active))))
            {
                return;
            };
            var found:Array = [];
            try
            {
                if ((lastMap is DisplayObjectContainer))
                {
                    collect(DisplayObjectContainer(lastMap), found);
                };
                if ((lastExt is DisplayObjectContainer))
                {
                    collect(DisplayObjectContainer(lastExt), found);
                };
            }
            catch(err:Error)
            {
                return;
            };
            var size:Number = Math.min(Mobile.touchPx(SIZE_MM), SIZE_MAX);
            var boxes:Array = [];
            var rooms:Array = [];
            for each (o in found)
            {
                box = hitBox(o);
                boxes.push(box);
                rooms.push(room(box, size));
            };
            i = 0;
            while (i < found.length)
            {
                b = boxes[i];
                if (!(((b == null) || (b.width <= 0)) || (b.height <= 0)))
                {
                    if (!((b.width >= size) && (b.height >= size)))
                    {
                        if (shown(found[i], b))
                        {
                            mine = rooms[i];
                            ok = true;
                            j = 0;
                            while (((j < found.length) && (ok)))
                            {
                                if (!(((j == i) || (boxes[j] == null)) || (related(found[i], found[j]))))
                                {
                                    theirs = ((rooms[j] != null) ? Rectangle(rooms[j]).union(boxes[j]) : boxes[j]);
                                    if (mine.intersects(theirs))
                                    {
                                        ok = keepOff(mine, b, boxes[j]);
                                    };
                                };
                                j = (j + 1);
                            };
                            if (ok)
                            {
                                pad(found[i], mine, size);
                            };
                        };
                    };
                };
                i = (i + 1);
            };
        }

        private static function room(_arg_1:Rectangle, _arg_2:Number):Rectangle
        {
            if (_arg_1 == null)
            {
                return (null);
            };
            return (new Rectangle((_arg_1.x - (Math.max(0, (_arg_2 - _arg_1.width)) / 2)), (_arg_1.y - (Math.max(0, (_arg_2 - _arg_1.height)) / 2)), Math.max(_arg_1.width, _arg_2), Math.max(_arg_1.height, _arg_2)));
        }

        private static function collect(_arg_1:DisplayObjectContainer, _arg_2:Array):void
        {
            var _local_4:DisplayObject;
            var _local_5:InteractiveObject;
            var _local_6:DisplayObjectContainer;
            var _local_3:int;
            while (_local_3 < _arg_1.numChildren)
            {
                _local_4 = _arg_1.getChildAt(_local_3);
                if (!(((_local_4 == null) || (!(_local_4.visible))) || (_local_4.name == PAD)))
                {
                    _local_5 = (_local_4 as InteractiveObject);
                    if ((_local_4 is SimpleButton))
                    {
                        if (((_local_5.mouseEnabled) && (!(_local_4.name == WALK_AREA))))
                        {
                            _arg_2.push(_local_5);
                        };
                    }
                    else
                    {
                        if ((((!(_local_5 == null)) && (_local_5.mouseEnabled)) && ((((_local_5.hasEventListener(MouseEvent.CLICK)) || (_local_5.hasEventListener(MouseEvent.MOUSE_DOWN))) || (_local_5.hasEventListener(MouseEvent.MOUSE_UP))) || ((_local_4 is Sprite) && (Sprite(_local_4).buttonMode)))))
                        {
                            _arg_2.push(_local_5);
                        }
                        else
                        {
                            _local_6 = (_local_4 as DisplayObjectContainer);
                            if (((!(_local_6 == null)) && (_local_6.mouseChildren)))
                            {
                                collect(_local_6, _arg_2);
                            };
                        };
                    };
                };
                _local_3++;
            };
        }

        private static function hitBox(_arg_1:InteractiveObject):Rectangle
        {
            var _local_2:SimpleButton = (_arg_1 as SimpleButton);
            if (_local_2 == null)
            {
                return (_arg_1.getBounds(stage));
            };
            var _local_3:DisplayObject = _local_2.hitTestState;
            if (_local_3 == null)
            {
                return (null);
            };
            var _local_4:Matrix = _local_3.transform.matrix;
            _local_4.concat(stageMatrix(_local_2));
            return (TouchTargets.span(_local_3.getBounds(_local_3), _local_4));
        }

        private static function shown(_arg_1:InteractiveObject, _arg_2:Rectangle):Boolean
        {
            var _local_5:DisplayObject;
            if (opacity(_arg_1) <= 0.05)
            {
                return (false);
            };
            if (inked(_arg_1, _arg_2))
            {
                return (true);
            };
            var _local_3:DisplayObjectContainer = _arg_1.parent;
            if (((((!(_arg_1 is SimpleButton)) || (_local_3 == null)) || (_local_3 == lastMap)) || (_local_3 == lastExt)))
            {
                return (false);
            };
            var _local_4:int;
            while (_local_4 < _local_3.numChildren)
            {
                _local_5 = _local_3.getChildAt(_local_4);
                if ((((!(_local_5 == _arg_1)) && (_local_5.visible)) && (inked(_local_5, _arg_2))))
                {
                    return (true);
                };
                _local_4++;
            };
            return (false);
        }

        private static function inked(d:DisplayObject, box:Rectangle):Boolean
        {
            var bmd:BitmapData;
            var w:int = Math.ceil(box.width);
            var h:int = Math.ceil(box.height);
            if (((((w <= 0) || (h <= 0)) || (w > 0x0200)) || (h > 0x0200)))
            {
                return (true);
            };
            var m:Matrix = stageMatrix(d);
            m.translate(-(box.x), -(box.y));
            bmd = new BitmapData(w, h, true, 0);
            try
            {
                bmd.draw(d, m);
            }
            catch(err:Error)
            {
                bmd.dispose();
                return (true);
            };
            var seen:Boolean = (!(bmd.getColorBoundsRect(0xF0000000, 0, false).isEmpty()));
            bmd.dispose();
            return (seen);
        }

        private static function opacity(_arg_1:DisplayObject):Number
        {
            var _local_2:Number = 1;
            var _local_3:DisplayObject = _arg_1;
            while (((!(_local_3 == null)) && (!(_local_3 == stage))))
            {
                _local_2 = (_local_2 * _local_3.alpha);
                _local_3 = _local_3.parent;
            };
            return (_local_2);
        }

        private static function stageMatrix(_arg_1:DisplayObject):Matrix
        {
            var _local_2:Matrix = new Matrix();
            var _local_3:DisplayObject = _arg_1;
            while (((!(_local_3 == null)) && (!(_local_3 == stage))))
            {
                _local_2.concat(_local_3.transform.matrix);
                _local_3 = _local_3.parent;
            };
            return (_local_2);
        }

        private static function related(_arg_1:DisplayObject, _arg_2:DisplayObject):Boolean
        {
            var _local_3:DisplayObjectContainer = (_arg_1 as DisplayObjectContainer);
            var _local_4:DisplayObjectContainer = (_arg_2 as DisplayObjectContainer);
            return (((!(_local_3 == null)) && (_local_3.contains(_arg_2))) || ((!(_local_4 == null)) && (_local_4.contains(_arg_1))));
        }

        private static function keepOff(_arg_1:Rectangle, _arg_2:Rectangle, _arg_3:Rectangle):Boolean
        {
            var _local_4:Number = Math.max((_arg_3.left - _arg_2.right), (_arg_2.left - _arg_3.right));
            var _local_5:Number = Math.max((_arg_3.top - _arg_2.bottom), (_arg_2.top - _arg_3.bottom));
            if (((_local_4 < 0) && (_local_5 < 0)))
            {
                return ((_arg_3.width <= _arg_1.width) && (_arg_3.height <= _arg_1.height));
            };
            if (_local_4 >= _local_5)
            {
                if (_arg_3.left >= _arg_2.right)
                {
                    _arg_1.right = Math.min(_arg_1.right, ((_arg_2.right + _arg_3.left) / 2));
                }
                else
                {
                    _arg_1.left = Math.max(_arg_1.left, ((_arg_3.right + _arg_2.left) / 2));
                };
            }
            else
            {
                if (_arg_3.top >= _arg_2.bottom)
                {
                    _arg_1.bottom = Math.min(_arg_1.bottom, ((_arg_2.bottom + _arg_3.top) / 2));
                }
                else
                {
                    _arg_1.top = Math.max(_arg_1.top, ((_arg_3.bottom + _arg_2.top) / 2));
                };
            };
            return (true);
        }

        private static function pad(_arg_1:InteractiveObject, _arg_2:Rectangle, _arg_3:Number):void
        {
            if (_arg_1.parent == null)
            {
                return;
            };
            var _local_4:Point = _arg_1.parent.globalToLocal(_arg_2.topLeft);
            var _local_5:Point = _arg_1.parent.globalToLocal(_arg_2.bottomRight);
            var _local_6:Rectangle = new Rectangle(Math.min(_local_4.x, _local_5.x), Math.min(_local_4.y, _local_5.y), Math.abs((_local_5.x - _local_4.x)), Math.abs((_local_5.y - _local_4.y)));
            var _local_7:Matrix = stageMatrix(_arg_1);
            var _local_8:Number = Math.sqrt(((_local_7.a * _local_7.a) + (_local_7.b * _local_7.b)));
            var _local_9:Number = Math.sqrt(((_local_7.c * _local_7.c) + (_local_7.d * _local_7.d)));
            if (((!(_local_8 > 0)) || (!(_local_9 > 0))))
            {
                return;
            };
            TouchTargets.pad(_arg_1, (_arg_3 / _local_8), (_arg_3 / _local_9), _local_6);
            padded.push(_arg_1);
        }

        private static function unpadAll():void
        {
            var _local_1:InteractiveObject;
            for each (_local_1 in padded)
            {
                try
                {
                    TouchTargets.unpad(_local_1);
                }
                catch(err:Error)
                {
                };
            };
            padded = [];
        }


    }
}//package liteAssets.mobile

