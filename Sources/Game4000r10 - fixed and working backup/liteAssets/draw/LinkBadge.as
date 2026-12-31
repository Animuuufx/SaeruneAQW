// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.LinkBadge

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.display.Sprite;
    import flash.display.BitmapData;
    import flash.geom.Rectangle;
    import flash.display.Bitmap;
    import flash.text.TextField;
    import flash.display.DisplayObjectContainer;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.utils.*;

    public class LinkBadge 
    {

        private static const DELAY:int = 2000;
        private static const REST_X:Number = -41;
        private static const REST_Y:Number = -1;
        private static const LOST:String = "Connection lost. Reconnecting...";
        private static const BACK:String = "Connection restored.";
        private static var game:MovieClip;
        private static var box:Sprite;
        private static var spin:MovieClip;
        private static var art:BitmapData;
        private static var artAt:Rectangle;
        private static var waitId:uint;
        private static var waiting:Boolean;


        public static function lost(_arg_1:MovieClip):void
        {
            if (_arg_1 == null)
            {
                return;
            };
            game = _arg_1;
            if (((!(box == null)) || (waiting)))
            {
                return;
            };
            waiting = true;
            waitId = setTimeout(show, DELAY);
        }

        public static function back():void
        {
            var _local_1:* = (!(box == null));
            clear();
            if (_local_1)
            {
                try
                {
                    msgBox().notify(BACK);
                }
                catch(e:Error)
                {
                };
            };
        }

        public static function clear():void
        {
            if (waiting)
            {
                clearTimeout(waitId);
            };
            waiting = false;
            if (spin != null)
            {
                spin.stop();
            };
            if (box == null)
            {
                return;
            };
            box.removeEventListener(Event.ENTER_FRAME, onFrame);
            if (box.parent != null)
            {
                box.parent.removeChild(box);
            };
            box = null;
        }

        private static function msgBox():MovieClip
        {
            try
            {
                return (game.MsgBox as MovieClip);
            }
            catch(e:Error)
            {
            };
            return (null);
        }

        private static function show():void
        {
            var mb:MovieClip;
            var bar:Bitmap;
            var mid:Number;
            var t:TextField;
            var w:Number;
            var x0:int;
            var p:DisplayObjectContainer;
            var src:MovieClip;
            var b:Rectangle;
            waiting = false;
            mb = msgBox();
            if (((mb == null) || (mb.parent == null)))
            {
                return;
            };
            try
            {
                if (art == null)
                {
                    src = (mb.mcNoticeBubble.getChildAt(0) as MovieClip);
                    b = src.getBounds(src);
                    art = new BitmapData(Math.ceil(b.width), Math.ceil(b.height), true, 0);
                    art.draw(src, new Matrix(1, 0, 0, 1, -(b.x), -(b.y)));
                    artAt = new Rectangle((src.x + b.x), (src.y + b.y), b.width, b.height);
                };
                bar = new Bitmap(art);
                bar.x = artAt.x;
                bar.y = artAt.y;
                mid = (artAt.y + (artAt.height / 2));
                t = MailArt.tf(12, 0xFFFFFF);
                t.antiAliasType = AntiAliasType.NORMAL;
                t.gridFitType = GridFitType.PIXEL;
                t.text = LOST;
                MailArt.cover(t);
                if (spin == null)
                {
                    spin = new ((getDefinitionByName("ConnDetailMC") as Class))(game).mcSpinner;
                };
                spin.scaleX = (spin.scaleY = 0.11);
                w = ((spin.width + 6) + t.width);
                x0 = int(int(((artAt.x + (artAt.width / 2)) - (w / 2))));
                spin.x = (x0 + (spin.width / 2));
                spin.y = mid;
                t.x = int(((x0 + spin.width) + 6));
                t.y = (int((mid - (t.height / 2))) + 1);
                box = new Sprite();
                box.mouseEnabled = false;
                box.mouseChildren = false;
                box.addChild(bar);
                box.addChild(spin);
                box.addChild(t);
                box.x = (mb.x + REST_X);
                box.y = (mb.y + REST_Y);
                box.visible = (!(mb.visible));
                p = mb.parent;
                p.addChild(box);
                spin.play();
                box.addEventListener(Event.ENTER_FRAME, onFrame);
            }
            catch(e:Error)
            {
                clear();
            };
        }

        private static function onFrame(_arg_1:Event):void
        {
            if (((box == null) || (box.parent == null)))
            {
                clear();
                return;
            };
            var _local_2:MovieClip = msgBox();
            var _local_3:Boolean = ((_local_2 == null) || (!(_local_2.visible)));
            if (box.visible != _local_3)
            {
                box.visible = _local_3;
                if (((_local_3) && (!(box.parent.getChildIndex(box) == (box.parent.numChildren - 1)))))
                {
                    box.parent.setChildIndex(box, (box.parent.numChildren - 1));
                };
            };
        }


    }
}//package liteAssets.draw

