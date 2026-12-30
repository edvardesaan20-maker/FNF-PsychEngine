package options;

class HealthBarSettingsSubState extends BaseOptionsMenu
{
	public function new()
	{
		title = Language.getPhrase('healthbar_menu', 'Healthbar Settings');
		rpcTitle = 'Healthbar Settings Menu'; //for Discord Rich Presence

		var option:Option = new Option('Colored Health Bar',
			'If unchecked, the health bar is the classic red / green instead of using character colors.',
			'coloredHealthBar',
			BOOL);
		addOption(option);

		var option:Option = new Option('Smooth Health Bar',
			'If checked, the health bar and icons move smoothly instead of jumping.',
			'smoothHealth',
			BOOL);
		addOption(option);

		var option:Option = new Option('Health Bar Opacity',
			'How much transparent should the health bar and icons be.',
			'healthBarAlpha',
			PERCENT);
		option.scrollSpeed = 1.6;
		option.minValue = 0.0;
		option.maxValue = 1;
		option.changeValue = 0.1;
		option.decimals = 1;
		addOption(option);

		var option:Option = new Option('Moving Bar Stripes',
			'If checked, the health bar has slanted stripes that slowly move.',
			'barStripes',
			BOOL);
		addOption(option);

		var option:Option = new Option('Stripe Speed',
			'How fast the stripes move (pixels per second).',
			'stripeSpeed',
			INT);
		option.scrollSpeed = 40;
		option.minValue = 5;
		option.maxValue = 120;
		option.changeValue = 5;
		addOption(option);

		var option:Option = new Option('Stripe Opacity',
			'How dark the stripes are.',
			'stripeAlpha',
			PERCENT);
		option.scrollSpeed = 1.6;
		option.minValue = 0.1;
		option.maxValue = 1;
		option.changeValue = 0.05;
		option.decimals = 2;
		addOption(option);


		super();
	}
}
