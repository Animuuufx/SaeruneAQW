package
{
    import flash.display.DisplayObject;
    import flash.display.DisplayObjectContainer;
    import flash.display.InteractiveObject;
    import flash.display.MovieClip;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.text.TextField;

    /**
     * Handles the custom stat point allocation panel inside the Game client.
     *
     * Link the mcStatPanel MovieClip symbol to this class in Animate.
     */
    public class StatPointPanel extends MovieClip
    {
        public static var current:StatPointPanel;

        private var rootClass:MovieClip;
        private var savedAllocation:Object = {};
        private var pendingAllocation:Object = {};
        private var serverPoints:int = 0;
        private var hasServerData:Boolean = false;

        private var plusButtonNames:Array = [
            "mcStrPlus", "mcIntPlus", "mcDexPlus",
            "mcEndPlus", "mcWisPlus", "mcLuckPlus"
        ];

        private var minusButtonNames:Array = [
            "mcStrMinus", "mcIntMinus", "mcDexMinus",
            "mcEndMinus", "mcWisMinus", "mcLuckMinus"
        ];

        private var statKeys:Array = ["STR", "INT", "DEX", "END", "WIS", "LCK"];

        public function StatPointPanel()
        {
            addEventListener(Event.ADDED_TO_STAGE, onAddedToStage, false, 0, true);
        }

        private function onAddedToStage(event:Event):void
        {
            removeEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
            addEventListener(Event.REMOVED_FROM_STAGE, onRemovedFromStage, false, 0, true);

            rootClass = MovieClip(stage.getChildAt(0));
            current = this;

            bindButtons();
            loadFromPlayerData();
            refreshDisplay();
        }

        private function onRemovedFromStage(event:Event):void
        {
            unbindButtons();

            if (current == this)
            {
                current = null;
            }

            rootClass = null;
            removeEventListener(Event.REMOVED_FROM_STAGE, onRemovedFromStage);
            addEventListener(Event.ADDED_TO_STAGE, onAddedToStage, false, 0, true);
        }

        private function findControl(instanceName:String):DisplayObject
        {
            return findControlIn(this, instanceName);
        }

        private function findControlIn(container:DisplayObjectContainer, instanceName:String):DisplayObject
        {
            var i:int;
            var child:DisplayObject;
            var found:DisplayObject;

            for (i = 0; i < container.numChildren; i++)
            {
                child = container.getChildAt(i);
                if (child.name == instanceName)
                {
                    return child;
                }

                if (child is DisplayObjectContainer)
                {
                    found = findControlIn(DisplayObjectContainer(child), instanceName);
                    if (found != null)
                    {
                        return found;
                    }
                }
            }

            return null;
        }

        private function bindButtons():void
        {
            var i:int;
            var target:InteractiveObject;

            for (i = 0; i < plusButtonNames.length; i++)
            {
                target = findControl(String(plusButtonNames[i])) as InteractiveObject;
                if (target != null)
                {
                    target.addEventListener(MouseEvent.CLICK, onPlusClick, false, 0, true);
                }
            }

            for (i = 0; i < minusButtonNames.length; i++)
            {
                target = findControl(String(minusButtonNames[i])) as InteractiveObject;
                if (target != null)
                {
                    target.addEventListener(MouseEvent.CLICK, onMinusClick, false, 0, true);
                }
            }

            target = findControl("mcSaveStats") as InteractiveObject;
            if (target != null)
            {
                target.addEventListener(MouseEvent.CLICK, onSaveClick, false, 0, true);
            }

            target = findControl("mcResetStats") as InteractiveObject;
            if (target != null)
            {
                target.addEventListener(MouseEvent.CLICK, onResetClick, false, 0, true);
            }
        }

        private function unbindButtons():void
        {
            var i:int;
            var target:InteractiveObject;

            for (i = 0; i < plusButtonNames.length; i++)
            {
                target = findControl(String(plusButtonNames[i])) as InteractiveObject;
                if (target != null)
                {
                    target.removeEventListener(MouseEvent.CLICK, onPlusClick);
                }
            }

            for (i = 0; i < minusButtonNames.length; i++)
            {
                target = findControl(String(minusButtonNames[i])) as InteractiveObject;
                if (target != null)
                {
                    target.removeEventListener(MouseEvent.CLICK, onMinusClick);
                }
            }

            target = findControl("mcSaveStats") as InteractiveObject;
            if (target != null)
            {
                target.removeEventListener(MouseEvent.CLICK, onSaveClick);
            }

            target = findControl("mcResetStats") as InteractiveObject;
            if (target != null)
            {
                target.removeEventListener(MouseEvent.CLICK, onResetClick);
            }
        }

        private function loadFromPlayerData():void
        {
            if (rootClass == null || rootClass.world == null || rootClass.sfc == null)
            {
                return;
            }

            var leaf:Object = rootClass.world.uoTreeLeaf(rootClass.sfc.myUserName);
            if (leaf != null && leaf.statPoints != null && leaf.statAllocation != null)
            {
                receiveServerStats(int(leaf.statPoints), leaf.statAllocation);
            }
        }

        /**
         * Called by Game when the server sends the authoritative "stu" payload.
         */
        public function receiveServerStats(points:int, allocation:Object):void
        {
            var incoming:Object = normalizeAllocation(allocation);
            var hasPendingChanges:Boolean = hasServerData && !allocationsMatch(savedAllocation, pendingAllocation);
            var confirmsPending:Boolean = hasPendingChanges && allocationsMatch(incoming, pendingAllocation);

            serverPoints = Math.max(0, points);
            savedAllocation = incoming;

            // Gear, aura, and other stat refreshes must not erase unsaved button selections.
            // A response matching the pending allocation confirms that Save succeeded.
            if (!hasPendingChanges || confirmsPending)
            {
                pendingAllocation = copyAllocation(savedAllocation);
            }

            hasServerData = true;
            refreshDisplay();
        }

        private function normalizeAllocation(source:Object):Object
        {
            var result:Object = {};
            var key:String;
            var value:int;

            for each (key in statKeys)
            {
                value = 0;
                if (source != null && source.hasOwnProperty(key))
                {
                    value = int(source[key]);
                }

                if (value < 0)
                {
                    value = 0;
                }
                if (value > 999)
                {
                    value = 999;
                }

                result[key] = value;
            }

            return result;
        }

        private function copyAllocation(source:Object):Object
        {
            var result:Object = {};
            var key:String;

            for each (key in statKeys)
            {
                result[key] = int(source[key]);
            }

            return result;
        }

        private function getAllocationTotal(allocation:Object):int
        {
            var total:int = 0;
            var key:String;

            for each (key in statKeys)
            {
                total += int(allocation[key]);
            }

            return total;
        }

        private function getRemainingPoints():int
        {
            // Previously saved allocations can be moved or refunded before saving.
            return serverPoints + getAllocationTotal(savedAllocation) - getAllocationTotal(pendingAllocation);
        }

        private function getStatKey(buttonName:String):String
        {
            if (buttonName.indexOf("mcStr") == 0) return "STR";
            if (buttonName.indexOf("mcInt") == 0) return "INT";
            if (buttonName.indexOf("mcDex") == 0) return "DEX";
            if (buttonName.indexOf("mcEnd") == 0) return "END";
            if (buttonName.indexOf("mcWis") == 0) return "WIS";
            if (buttonName.indexOf("mcLuck") == 0) return "LCK";
            return "";
        }

        private function onPlusClick(event:MouseEvent):void
        {
            var target:DisplayObject = event.currentTarget as DisplayObject;
            if (target != null)
            {
                adjustStat(getStatKey(target.name), 1);
            }
        }

        private function onMinusClick(event:MouseEvent):void
        {
            var target:DisplayObject = event.currentTarget as DisplayObject;
            if (target != null)
            {
                adjustStat(getStatKey(target.name), -1);
            }
        }

        private function adjustStat(key:String, amount:int):void
        {
            if (!hasServerData || key == "")
            {
                return;
            }

            var nextValue:int = int(pendingAllocation[key]) + amount;

            if (nextValue < 0 || nextValue > 999)
            {
                return;
            }

            if (amount > 0 && getRemainingPoints() <= 0)
            {
                return;
            }

            pendingAllocation[key] = nextValue;
            refreshDisplay();
        }

        private function onResetClick(event:MouseEvent):void
        {
            if (!hasServerData)
            {
                return;
            }

            pendingAllocation = copyAllocation(savedAllocation);
            refreshDisplay();
        }

        private function onSaveClick(event:MouseEvent):void
        {
            if (!hasServerData || rootClass == null || rootClass.sfc == null || !rootClass.sfc.isConnected)
            {
                return;
            }

            if (getRemainingPoints() < 0 || allocationsMatch(savedAllocation, pendingAllocation))
            {
                return;
            }

            // The server revalidates the point balance and stat caps before persisting.
            rootClass.sfc.sendXtMessage(
                "zm",
                "saveStatPoints",
                [
                    String(pendingAllocation["STR"]),
                    String(pendingAllocation["INT"]),
                    String(pendingAllocation["DEX"]),
                    String(pendingAllocation["END"]),
                    String(pendingAllocation["WIS"]),
                    String(pendingAllocation["LCK"])
                ],
                "str",
                1
            );
        }

        private function allocationsMatch(first:Object, second:Object):Boolean
        {
            var key:String;

            for each (key in statKeys)
            {
                if (int(first[key]) != int(second[key]))
                {
                    return false;
                }
            }

            return true;
        }

        private function setField(fieldName:String, value:String):void
        {
            var field:TextField = findControl(fieldName) as TextField;
            if (field != null)
            {
                field.text = value;
            }
            else
            {
                trace("[StatPointPanel] Missing text field: " + fieldName);
            }
        }

        private function refreshDisplay():void
        {
            setField("strStatPoints", String(hasServerData ? getRemainingPoints() : 0));
            setField("strStrength", String(pendingAllocation["STR"] == null ? 0 : pendingAllocation["STR"]));
            setField("strIntellect", String(pendingAllocation["INT"] == null ? 0 : pendingAllocation["INT"]));
            setField("strDexterity", String(pendingAllocation["DEX"] == null ? 0 : pendingAllocation["DEX"]));
            setField("strEndurance", String(pendingAllocation["END"] == null ? 0 : pendingAllocation["END"]));
            setField("strWisdom", String(pendingAllocation["WIS"] == null ? 0 : pendingAllocation["WIS"]));
            setField("strLuck", String(pendingAllocation["LCK"] == null ? 0 : pendingAllocation["LCK"]));
        }
    }
}
