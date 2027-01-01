package utils
{
    import flash.display.DisplayObject;
    import flash.display.MovieClip;
    import flash.display.Stage;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.geom.Point;

    /**
     * Lightweight vertical scroller for a masked MovieClip.
     *
     * The fourth constructor argument is the scroll distance for a full
     * mouse-wheel notch. The scrollbar may contain a thumb named "h",
     * "mcSlider", "thumb", or "slider", and optional arrows named "a1"/"a2"
     * or "btnUp"/"btnDown".
     */
    public class ScrollHandler
    {
        private var maskClip:MovieClip;
        private var content:MovieClip;
        private var bar:MovieClip;
        private var scrollStep:Number;

        private var stageRef:Stage;
        private var thumb:MovieClip;
        private var track:MovieClip;
        private var upArrow:DisplayObject;
        private var downArrow:DisplayObject;

        private var baseY:Number = 0;
        private var scrollY:Number = 0;
        private var maxScroll:Number = 0;
        private var trackTop:Number = 0;
        private var trackHeight:Number = 0;
        private var thumbHeight:Number = 0;
        private var dragOffset:Number = 0;
        private var isDragging:Boolean = false;
        private var isOpen:Boolean = false;

        public function ScrollHandler(
            maskTarget:MovieClip,
            contentTarget:MovieClip,
            scrollBar:MovieClip,
            step:Number = 120
        )
        {
            this.maskClip = maskTarget;
            this.content = contentTarget;
            this.bar = scrollBar;
            this.scrollStep = Math.max(1, step);

            if (this.content != null)
            {
                this.baseY = this.content.y;
            }

            if (this.bar != null)
            {
                this.thumb = this.findMovieClip(["h", "mcSlider", "thumb", "slider"]);
                this.track = this.findMovieClip(["b", "track"]);
                this.upArrow = this.findChild(["a1", "btnUp"]);
                this.downArrow = this.findChild(["a2", "btnDown"]);
            }
        }

        public function open():void
        {
            if (this.isOpen || this.maskClip == null || this.content == null)
            {
                return;
            }

            this.isOpen = true;
            this.content.mask = this.maskClip;

            var contentBounds = this.content.getBounds(this.content);
            this.maxScroll = Math.max(0, contentBounds.height - this.maskClip.height);
            this.scrollY = 0;
            this.content.y = this.baseY;

            this.refreshScrollbar();

            if (this.bar != null)
            {
                this.bar.addEventListener(MouseEvent.MOUSE_DOWN, this.onBarMouseDown, false, 0, true);
            }

            if (this.upArrow != null)
            {
                this.upArrow.addEventListener(MouseEvent.CLICK, this.onUpClick, false, 0, true);
            }

            if (this.downArrow != null)
            {
                this.downArrow.addEventListener(MouseEvent.CLICK, this.onDownClick, false, 0, true);
            }

            this.attachStage();
            this.content.addEventListener(Event.REMOVED_FROM_STAGE, this.onContentRemoved, false, 0, true);
        }

        public function close():void
        {
            if (!this.isOpen)
            {
                return;
            }

            this.isOpen = false;
            this.stopDragging();
            this.detachStage();

            if (this.bar != null)
            {
                this.bar.removeEventListener(MouseEvent.MOUSE_DOWN, this.onBarMouseDown);
            }

            if (this.upArrow != null)
            {
                this.upArrow.removeEventListener(MouseEvent.CLICK, this.onUpClick);
            }

            if (this.downArrow != null)
            {
                this.downArrow.removeEventListener(MouseEvent.CLICK, this.onDownClick);
            }

            if (this.content != null)
            {
                this.content.removeEventListener(Event.REMOVED_FROM_STAGE, this.onContentRemoved);
                if (this.content.mask == this.maskClip)
                {
                    this.content.mask = null;
                }
            }
        }

        private function attachStage():void
        {
            if (this.content == null || this.content.stage == null)
            {
                return;
            }

            this.stageRef = this.content.stage;
            this.stageRef.addEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true, 0, true);
        }

        private function detachStage():void
        {
            if (this.stageRef != null)
            {
                this.stageRef.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true);
                this.stageRef.removeEventListener(MouseEvent.MOUSE_MOVE, this.onStageMouseMove);
                this.stageRef.removeEventListener(MouseEvent.MOUSE_UP, this.onStageMouseUp);
                this.stageRef = null;
            }
        }

        private function onContentRemoved(event:Event):void
        {
            this.close();
        }

        private function onStageWheel(event:MouseEvent):void
        {
            if (!this.isOpen || this.maxScroll <= 0 || this.maskClip == null)
            {
                return;
            }

            if (!this.maskClip.hitTestPoint(event.stageX, event.stageY, true))
            {
                return;
            }

            this.setScroll(this.scrollY - ((event.delta / 3) * this.scrollStep));
            event.stopPropagation();
        }

        private function onBarMouseDown(event:MouseEvent):void
        {
            if (!this.isOpen || this.maxScroll <= 0 || this.bar == null || this.stageRef == null)
            {
                return;
            }

            var targetName:String = event.target.name;
            if (targetName == "a1" || targetName == "a2" ||
                targetName == "btnUp" || targetName == "btnDown")
            {
                return;
            }

            if (this.thumb != null && event.target == this.thumb)
            {
                this.dragOffset = this.bar.mouseY - this.thumb.y;
                this.isDragging = true;
                this.stageRef.addEventListener(MouseEvent.MOUSE_MOVE, this.onStageMouseMove, false, 0, true);
                this.stageRef.addEventListener(MouseEvent.MOUSE_UP, this.onStageMouseUp, false, 0, true);
            }
            else if (this.thumb != null)
            {
                var targetY:Number = this.bar.mouseY - (this.thumb.height * 0.5);
                this.setFromThumbPosition(targetY);
            }
        }

        private function onStageMouseMove(event:MouseEvent):void
        {
            if (!this.isDragging || this.bar == null || this.thumb == null)
            {
                return;
            }

            this.setFromThumbPosition(this.bar.mouseY - this.dragOffset);
            event.updateAfterEvent();
        }

        private function onStageMouseUp(event:MouseEvent):void
        {
            this.stopDragging();
        }

        private function stopDragging():void
        {
            this.isDragging = false;

            if (this.stageRef != null)
            {
                this.stageRef.removeEventListener(MouseEvent.MOUSE_MOVE, this.onStageMouseMove);
                this.stageRef.removeEventListener(MouseEvent.MOUSE_UP, this.onStageMouseUp);
            }
        }

        private function onUpClick(event:MouseEvent):void
        {
            this.setScroll(this.scrollY - this.scrollStep);
        }

        private function onDownClick(event:MouseEvent):void
        {
            this.setScroll(this.scrollY + this.scrollStep);
        }

        private function setFromThumbPosition(position:Number):void
        {
            var travel:Number = this.trackHeight - this.thumbHeight;
            if (travel <= 0)
            {
                this.setScroll(0);
                return;
            }

            var clamped:Number = Math.max(this.trackTop, Math.min(this.trackTop + travel, position));
            this.setScroll(((clamped - this.trackTop) / travel) * this.maxScroll);
        }

        private function setScroll(value:Number):void
        {
            if (this.content == null)
            {
                return;
            }

            this.scrollY = Math.max(0, Math.min(this.maxScroll, value));
            this.content.y = Math.round(this.baseY - this.scrollY);
            this.updateThumb();
        }

        private function refreshScrollbar():void
        {
            if (this.bar == null)
            {
                return;
            }

            this.bar.visible = (this.maxScroll > 0);
            if (this.maxScroll <= 0 || this.thumb == null)
            {
                return;
            }

            var trackHeightValue:Number = (this.track != null) ? this.track.height : this.bar.height;
            this.trackTop = (this.track != null) ? this.track.y : 0;
            this.trackHeight = Math.max(0, trackHeightValue);
            this.thumbHeight = this.thumb.height;

            if (this.trackHeight > 0 && this.thumbHeight > this.trackHeight)
            {
                this.thumbHeight = this.trackHeight;
                this.thumb.height = this.thumbHeight;
            }

            this.updateThumb();
        }

        private function updateThumb():void
        {
            if (this.thumb == null || this.maxScroll <= 0)
            {
                return;
            }

            var travel:Number = this.trackHeight - this.thumbHeight;
            this.thumb.y = this.trackTop + ((travel > 0) ? ((this.scrollY / this.maxScroll) * travel) : 0);
        }

        private function findMovieClip(names:Array):MovieClip
        {
            var child:DisplayObject;
            for each (var name:String in names)
            {
                child = this.findChildByName(name);
                if (child is MovieClip)
                {
                    return MovieClip(child);
                }
            }
            return null;
        }

        private function findChild(names:Array):DisplayObject
        {
            for each (var name:String in names)
            {
                var child:DisplayObject = this.findChildByName(name);
                if (child != null)
                {
                    return child;
                }
            }
            return null;
        }

        private function findChildByName(instanceName:String):DisplayObject
        {
            if (this.bar == null)
            {
                return null;
            }

            for (var i:int = 0; i < this.bar.numChildren; i++)
            {
                var child:DisplayObject = this.bar.getChildAt(i);
                if (child.name == instanceName)
                {
                    return child;
                }
            }
            return null;
        }
    }
}
