package objects;

import flixel.math.FlxRect;

class Bar extends FlxSpriteGroup
{
	public var leftBar:FlxSprite;
	public var rightBar:FlxSprite;
	public var bg:FlxSprite;
	public var valueFunction:Void->Float = null;
	public var percent(default, set):Float = 0;
	public var bounds:Dynamic = {min: 0, max: 1};
	public var leftToRight(default, set):Bool = true;
	public var barCenter(default, null):Float = 0;

	// you might need to change this if you want to use a custom bar
	public var barWidth(default, set):Int = 1;
	public var barHeight(default, set):Int = 1;
	public var barOffset:FlxPoint = new FlxPoint(3, 3);

	public function new(x:Float, y:Float, image:String = 'healthBar', valueFunction:Void->Float = null, boundX:Float = 0, boundY:Float = 1)
	{
		super(x, y);
		
		this.valueFunction = valueFunction;
		setBounds(boundX, boundY);
		
		bg = new FlxSprite().loadGraphic(Paths.image(image));
		bg.antialiasing = ClientPrefs.data.antialiasing;
		barWidth = Std.int(bg.width - 6);
		barHeight = Std.int(bg.height - 6);

		leftBar = new FlxSprite().makeGraphic(Std.int(bg.width), Std.int(bg.height), FlxColor.WHITE);
		//leftBar.color = FlxColor.WHITE;
		leftBar.antialiasing = antialiasing = ClientPrefs.data.antialiasing;

		rightBar = new FlxSprite().makeGraphic(Std.int(bg.width), Std.int(bg.height), FlxColor.WHITE);
		rightBar.color = FlxColor.BLACK;
		rightBar.antialiasing = ClientPrefs.data.antialiasing;

		add(leftBar);
		add(rightBar);
		add(bg);
		regenerateClips();
	}

	// moving slanted stripes drawn over the fill (under the bar frame)
	public var stripes:FlxSprite = null;
	var stripeOffset:Float = 0;
	static inline var STRIPE_PERIOD:Int = 24;
	static inline var STRIPE_WIDTH:Int = 10;
	public var stripeSpeed:Float = 28; // pixels per second

	public function enableStripes():Void
	{
		if(stripes != null) return;
		var w:Int = barWidth + STRIPE_PERIOD;
		var h:Int = barHeight;
		var bmd:openfl.display.BitmapData = new openfl.display.BitmapData(w, h, true, 0x00000000);
		var slant:Float = 0.4; // how far the stripes lean (pixels shifted per row)
		for(y in 0...h)
		{
			var shift:Int = Std.int((h - 1 - y) * slant);
			for(x in 0...w)
			{
				var m:Int = (x - shift) % STRIPE_PERIOD;
				if(m < 0) m += STRIPE_PERIOD;
				if(m < STRIPE_WIDTH) bmd.setPixel32(x, y, 0xFF000000);
			}
		}
		stripes = new FlxSprite().loadGraphic(bmd);
		stripes.antialiasing = ClientPrefs.data.antialiasing;
		stripes.scrollFactor.set();
		insert(members.indexOf(bg), stripes);
		stripes.alpha = ClientPrefs.data.stripeAlpha * alpha;
		stripeSpeed = ClientPrefs.data.stripeSpeed;
		stripes.clipRect = new FlxRect(0, 0, barWidth, barHeight);
		updateStripes(0);
	}

	function updateStripes(elapsed:Float):Void
	{
		if(stripes == null) return;
		stripeOffset = (stripeOffset + stripeSpeed * elapsed) % STRIPE_PERIOD;
		var o:Float = Std.int(stripeOffset);
		// the sprite moves right while its visible window stays on the bar
		stripes.setPosition(bg.x + barOffset.x - STRIPE_PERIOD + o, bg.y + barOffset.y);
		var clip:FlxRect = stripes.clipRect;
		clip.x = STRIPE_PERIOD - o;
		clip.y = 0;
		clip.width = barWidth;
		clip.height = barHeight;
		stripes.clipRect = clip;
	}

	public var enabled:Bool = true;
	override function update(elapsed:Float) {
		if(!enabled)
		{
			super.update(elapsed);
			return;
		}

		if(valueFunction != null)
		{
			var value:Null<Float> = FlxMath.remapToRange(FlxMath.bound(valueFunction(), bounds.min, bounds.max), bounds.min, bounds.max, 0, 100);
			percent = (value != null ? value : 0);
		}
		else percent = 0;
		super.update(elapsed);
		updateStripes(elapsed);
	}
	
	public function setBounds(min:Float, max:Float)
	{
		bounds.min = min;
		bounds.max = max;
	}

	public function setColors(left:FlxColor = null, right:FlxColor = null)
	{
		if (left != null)
			leftBar.color = left;
		if (right != null)
			rightBar.color = right;
	}

	public function updateBar()
	{
		if(leftBar == null || rightBar == null) return;

		leftBar.setPosition(bg.x, bg.y);
		rightBar.setPosition(bg.x, bg.y);

		var leftSize:Float = 0;
		if(leftToRight) leftSize = FlxMath.lerp(0, barWidth, percent / 100);
		else leftSize = FlxMath.lerp(0, barWidth, 1 - percent / 100);

		leftBar.clipRect.width = leftSize;
		leftBar.clipRect.height = barHeight;
		leftBar.clipRect.x = barOffset.x;
		leftBar.clipRect.y = barOffset.y;

		rightBar.clipRect.width = barWidth - leftSize;
		rightBar.clipRect.height = barHeight;
		rightBar.clipRect.x = barOffset.x + leftSize;
		rightBar.clipRect.y = barOffset.y;

		barCenter = leftBar.x + leftSize + barOffset.x;

		// flixel is retarded
		leftBar.clipRect = leftBar.clipRect;
		rightBar.clipRect = rightBar.clipRect;
	}

	public function regenerateClips()
	{
		if(leftBar != null)
		{
			leftBar.setGraphicSize(Std.int(bg.width), Std.int(bg.height));
			leftBar.updateHitbox();
			leftBar.clipRect = new FlxRect(0, 0, Std.int(bg.width), Std.int(bg.height));
		}
		if(rightBar != null)
		{
			rightBar.setGraphicSize(Std.int(bg.width), Std.int(bg.height));
			rightBar.updateHitbox();
			rightBar.clipRect = new FlxRect(0, 0, Std.int(bg.width), Std.int(bg.height));
		}
		updateBar();
	}

	private function set_percent(value:Float)
	{
		var doUpdate:Bool = false;
		if(value != percent) doUpdate = true;
		percent = value;

		if(doUpdate) updateBar();
		return value;
	}

	private function set_leftToRight(value:Bool)
	{
		leftToRight = value;
		updateBar();
		return value;
	}

	private function set_barWidth(value:Int)
	{
		barWidth = value;
		regenerateClips();
		return value;
	}

	private function set_barHeight(value:Int)
	{
		barHeight = value;
		regenerateClips();
		return value;
	}
}