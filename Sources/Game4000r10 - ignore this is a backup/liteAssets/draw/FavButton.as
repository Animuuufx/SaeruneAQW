// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.FavButton

package liteAssets.draw
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.display.Graphics;
    import flash.events.MouseEvent;
    import flash.events.*;

    public class FavButton extends Sprite 
    {

        private var size:int;
        private var item:Object;
        private var rootClass:MovieClip;
        private var allowBank:Boolean = false;
        private var state:int = 0;
        private var hover:Boolean = false;

        public function FavButton(_arg_1:int):void
        {
            this.size = _arg_1;
            visible = false;
            mouseEnabled = true;
            mouseChildren = false;
            buttonMode = true;
            addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            addEventListener(MouseEvent.MOUSE_OVER, this.onOver, false, 0, true);
            addEventListener(MouseEvent.MOUSE_OUT, this.onOut, false, 0, true);
            FavStore.addListener(this.refresh);
        }

        public function bind(_arg_1:Object, _arg_2:MovieClip, _arg_3:Boolean):void
        {
            this.item = _arg_1;
            this.rootClass = _arg_2;
            this.allowBank = _arg_3;
            this.refresh();
        }

        public function dispose():void
        {
            FavStore.removeListener(this.refresh);
            removeEventListener(MouseEvent.CLICK, this.onClick);
            removeEventListener(MouseEvent.MOUSE_OVER, this.onOver);
            removeEventListener(MouseEvent.MOUSE_OUT, this.onOut);
            this.item = null;
            this.rootClass = null;
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function refresh():void
        {
            if (((this.item == null) || (this.rootClass == null)))
            {
                visible = false;
                return;
            };
            var _local_1:Boolean = FavStore.has(this.item.ItemID);
            var _local_2:Boolean = FavStore.inInventory(this.item, this.rootClass);
            visible = (((_local_2) || (_local_1)) || (this.allowBank));
            this.state = ((_local_1) ? 1 : ((_local_2) ? 0 : 2));
            buttonMode = (!(this.state == 2));
            this.draw();
            if (this.hover)
            {
                this.showTip();
            };
        }

        private function plate(_arg_1:Graphics, _arg_2:Number, _arg_3:uint):void
        {
            var _local_4:Number = (this.size - (_arg_2 * 2));
            _arg_1.beginFill(_arg_3);
            _arg_1.drawRoundRect(_arg_2, _arg_2, _local_4, _local_4, (_local_4 * 0.46), (_local_4 * 0.46));
            _arg_1.endFill();
        }

        private function draw():void
        {
            var _local_1:Graphics = graphics;
            _local_1.clear();
            this.plate(_local_1, 0, 0);
            this.plate(_local_1, (this.size * 0.07), 1908770);
            this.plate(_local_1, (this.size * 0.14), 723981);
            this.plate(_local_1, (this.size * 0.21), 1579547);
            var _local_2:Number = (this.size * 0.29);
            var _local_3:Number = (this.size / 2);
            var _local_4:Number = ((this.size / 2) + (_local_2 * 0.1));
            if (this.state == 1)
            {
                _local_1.lineStyle(1, FavStore.GOLD_DARK, 1, true);
                _local_1.beginFill(FavStore.GOLD);
            }
            else
            {
                _local_1.lineStyle(1.6, (((this.hover) && (!(this.state == 2))) ? 0xFFFFFF : 0xDDDDDD), 1, true);
            };
            FavStore.drawStar(_local_1, _local_3, _local_4, _local_2);
            if (this.state == 1)
            {
                _local_1.endFill();
            };
            alpha = ((this.state == 2) ? 0.45 : 1);
        }

        private function showTip():void
        {
            var _local_1:String;
            if (((this.rootClass == null) || (this.rootClass.ui == null)))
            {
                return;
            };
            if (this.state == 1)
            {
                _local_1 = "Unfavorite";
            }
            else
            {
                if (this.state == 2)
                {
                    _local_1 = "Move this item to your inventory to favorite it.";
                }
                else
                {
                    _local_1 = "Favorite (protects from selling/discarding)";
                };
            };
            this.rootClass.ui.ToolTip.openWith({"str":_local_1});
        }

        private function onOver(_arg_1:MouseEvent):void
        {
            this.hover = true;
            this.draw();
            this.showTip();
        }

        private function onOut(_arg_1:MouseEvent):void
        {
            this.hover = false;
            this.draw();
            if (((!(this.rootClass == null)) && (!(this.rootClass.ui == null))))
            {
                this.rootClass.ui.ToolTip.close();
            };
        }

        private function onClick(_arg_1:MouseEvent):void
        {
            if (((this.item == null) || (this.rootClass == null)))
            {
                return;
            };
            if (this.state == 2)
            {
                this.rootClass.MsgBox.notify("Move this item to your inventory to favorite it.");
                return;
            };
            this.rootClass.mixer.playSound("Click");
            FavStore.toggle(this.item, this.rootClass);
        }


    }
}//package liteAssets.draw

