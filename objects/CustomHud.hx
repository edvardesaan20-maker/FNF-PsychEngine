package objects;

import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import states.PlayState;
import backend.Difficulty;

/**
 * Custom HUD (port of HUDCLAD.lua).
 *  - top: coloured time bar "Song (Difficulty)  0:54 | 2:27"
 *  - left column: Score / Misses / Accuracy / Health / NPS
 *  - right column: MAX COMBO / COMBO
 *  - bottom left: SICK / GOOD / BAD / SHIT
 *  - icon bop with tilt
 * In "Both" mode the columns are hidden (the game draws separate stats for each side).
 */
class CustomHud extends FlxSpriteGroup
{
	static inline var BAR_W:Int = 400;
	static inline var BAR_H:Int = 18;
	static inline var TEXT_SIZE:Int = 20;
	static inline var LINE_GAP:Int = 28;
	static inline var MARGIN:Int = 20;
	static inline var COL_W:Int = 300;

	static inline var WHITE:Int = 0xFFFFFFFF;
	static inline var GREEN:Int = 0xFF33FF55;
	static inline var ORANGE:Int = 0xFFFF9933;
	static inline var RED:Int = 0xFFFF3333;
	static inline var BLUE:Int = 0xFF3399FF;
	static inline var YELLOW:Int = 0xFFFFE633;
	static inline var GOLD:Int = 0xFFFFD700;
	static inline var CYAN:Int = 0xFF66DDFF;

	var game:PlayState;
	var dual:Bool;

	var tbBG:FlxSprite;
	var tbFill:FlxSprite;
	var tbTxt:FlxText;

	var tScore:FlxText;
	var tMisses:FlxText;
	var tAcc:FlxText;
	var tHealth:FlxText;
	var tNps:FlxText;
	var tMaxCombo:FlxText;
	var tCombo:FlxText;
	var tSick:FlxText;
	var tGood:FlxText;
	var tBad:FlxText;
	var tShit:FlxText;

	var maxCombo:Int = 0;
	var maxNps:Int = 0;

	var iconS:Float = 1;
	var iconA:Float = 0;
	var tiltDir:Int = 1;

	public function new(game:PlayState)
	{
		super(0, 0);
		this.game = game;
		this.dual = (PlayState.playMode == 2);

		var barY:Float = ClientPrefs.data.downScroll ? (FlxG.height - 44) : 19;
		var barX:Float = (FlxG.width - BAR_W) / 2;

		tbBG = new FlxSprite(barX - 3, barY - 3).makeGraphic(BAR_W + 6, BAR_H + 6, 0xFF000000);
		tbBG.alpha = 0.6;
		tbBG.scrollFactor.set();
		add(tbBG);

		tbFill = new FlxSprite(barX, barY).makeGraphic(BAR_W, BAR_H, 0xFFFFFFFF);
		tbFill.origin.set(0, BAR_H / 2);
		tbFill.scale.x = 0;
		tbFill.scrollFactor.set();
		var c:Character = game.playerChar;
		if(c != null) tbFill.color = FlxColor.fromRGB(c.healthColorArray[0], c.healthColorArray[1], c.healthColorArray[2]);
		add(tbFill);

		tbTxt = mk(barX, barY - 1, BAR_W, 16, FlxTextAlign.CENTER, WHITE);
		tbTxt.text = title() + '  0:00 | 0:00';

		var leftX:Float = MARGIN;
		var leftY:Float = FlxG.height / 2 - LINE_GAP * 2.5;
		tScore = mk(leftX, leftY, COL_W, TEXT_SIZE, FlxTextAlign.LEFT, WHITE);
		tMisses = mk(leftX, leftY + LINE_GAP, COL_W, TEXT_SIZE, FlxTextAlign.LEFT, WHITE);
		tAcc = mk(leftX, leftY + LINE_GAP * 2, COL_W, TEXT_SIZE, FlxTextAlign.LEFT, WHITE);
		tHealth = mk(leftX, leftY + LINE_GAP * 3, COL_W, TEXT_SIZE, FlxTextAlign.LEFT, WHITE);
		tNps = mk(leftX, leftY + LINE_GAP * 4, COL_W, TEXT_SIZE, FlxTextAlign.LEFT, WHITE);

		var rightX:Float = FlxG.width - COL_W - MARGIN;
		var rightY:Float = FlxG.height / 2 - LINE_GAP;
		tMaxCombo = mk(rightX, rightY, COL_W, TEXT_SIZE, FlxTextAlign.RIGHT, GOLD);
		tCombo = mk(rightX, rightY + LINE_GAP, COL_W, TEXT_SIZE, FlxTextAlign.RIGHT, WHITE);

		var judgeY:Float = FlxG.height - MARGIN - LINE_GAP * 4;
		tSick = mk(leftX, judgeY, COL_W, TEXT_SIZE, FlxTextAlign.LEFT, CYAN);
		tGood = mk(leftX, judgeY + LINE_GAP, COL_W, TEXT_SIZE, FlxTextAlign.LEFT, GREEN);
		tBad = mk(leftX, judgeY + LINE_GAP * 2, COL_W, TEXT_SIZE, FlxTextAlign.LEFT, YELLOW);
		tShit = mk(leftX, judgeY + LINE_GAP * 3, COL_W, TEXT_SIZE, FlxTextAlign.LEFT, RED);

		if(dual)
			for(t in [tScore, tMisses, tAcc, tHealth, tNps, tMaxCombo, tCombo, tSick, tGood, tBad, tShit])
				t.visible = false;
	}

	function mk(x:Float, y:Float, w:Float, size:Int, align:FlxTextAlign, color:Int):FlxText
	{
		var t:FlxText = new FlxText(x, y, w, "", size);
		t.setFormat(Paths.font("vcr.ttf"), size, color, align, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		t.borderSize = 1.5;
		t.scrollFactor.set();
		add(t);
		return t;
	}

	function title():String
	{
		var diff:String = Difficulty.getString();
		var name:String = PlayState.SONG.song;
		return (diff != null && diff != '') ? name + ' (' + diff + ')' : name;
	}

	static function fmtTime(ms:Float):String
	{
		if(ms < 0) return '0:00';
		var sec:Int = Math.floor(ms / 1000);
		var m:Int = Math.floor(sec / 60);
		sec = sec % 60;
		return m + ':' + (sec < 10 ? '0' : '') + sec;
	}

	function rainbow():Int
		return FlxColor.fromHSB(((haxe.Timer.stamp() * 0.5) % 1) * 360, 1, 1);

	/** called from PlayState on every non-sustain hit of the player */
	public function hit():Void
	{
		tCombo.scale.set(1.15, 1.15);
	}

	/** called from PlayState.beatHit */
	public function beat(curBeat:Int):Void
	{
		iconS = 1.2;
		tiltDir = -tiltDir;
		iconA = 15 * tiltDir;
	}

	public function tick(elapsed:Float):Void
	{
		game.hideStockHud();

		// time bar
		var songTime:Float = Conductor.songPosition;
		var songLength:Float = game.songLength;
		if(songLength > 0)
		{
			var p:Float = Math.max(0, Math.min(1, songTime / songLength));
			tbFill.scale.x = p;
			tbTxt.text = title() + '  ' + fmtTime(songTime) + ' | ' + fmtTime(songLength);
		}

		// icons
		var k:Float = Math.exp(-elapsed * 9);
		iconS = 1 + (iconS - 1) * k;
		iconA = iconA * k;
		game.iconP1.scale.set(iconS, iconS);
		game.iconP2.scale.set(iconS, iconS);
		game.iconP1.angle = iconA;
		game.iconP2.angle = -iconA;

		if(dual) return;

		// NPS
		while(game.npsTimes.length > 0 && game.npsTimes[0] < songTime - 1000) game.npsTimes.shift();
		var nps:Int = game.npsTimes.length;
		if(nps > maxNps) maxNps = nps;

		tScore.text = 'Score: ' + game.songScore;

		tMisses.text = 'Misses: ' + game.songMisses;
		var m:Int = game.songMisses;
		tMisses.color = (m == 0) ? rainbow() : (m <= 5 ? GREEN : (m <= 10 ? ORANGE : RED));

		if(game.ratingName == '?')
		{
			tAcc.text = 'Accuracy: ?';
			tAcc.color = WHITE;
		}
		else
		{
			var acc:Float = game.ratingPercent * 100;
			tAcc.text = 'Accuracy: ' + CoolUtil.floorDecimal(acc, 2) + '%';
			tAcc.color = (acc >= 100) ? rainbow() : (acc >= 90 ? BLUE : (acc >= 70 ? GREEN : (acc >= 60 ? YELLOW : RED)));
		}

		var hp:Int = Math.round(game.health / 2 * 100);
		tHealth.text = 'Health: ' + hp + '%';
		tHealth.color = (hp >= 50) ? GREEN : (hp >= 16 ? YELLOW : (hp >= 10 ? ORANGE : RED));

		tNps.text = 'NPS: ' + nps + ' (max ' + maxNps + ')';

		var combo:Int = game.combo;
		if(combo > maxCombo) maxCombo = combo;
		tMaxCombo.text = 'MAX COMBO: ' + maxCombo;
		tCombo.text = 'COMBO: ' + combo;
		var kc:Float = Math.exp(-elapsed * 14);
		var sc:Float = 1 + (tCombo.scale.x - 1) * kc;
		tCombo.scale.set(sc, sc);

		tSick.text = 'SICK: ' + game.ratingsData[0].hits;
		tGood.text = 'GOOD: ' + game.ratingsData[1].hits;
		tBad.text = 'BAD: ' + game.ratingsData[2].hits;
		tShit.text = 'SHIT: ' + game.ratingsData[3].hits;
	}
}
