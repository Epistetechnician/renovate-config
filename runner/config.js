module.exports = {
  platform: 'github',
  onboarding: true,
  onboardingConfig: {
    $schema: 'https://docs.renovatebot.com/renovate-schema.json',
    extends: ['github>Epistetechnician/renovate-config'],
  },
  requireConfig: 'optional',
  persistRepoData: true,
  optimizeForDisabled: true,
  repositories: process.env.RENOVATE_REPOSITORIES
    ? process.env.RENOVATE_REPOSITORIES.split(',').map((r) => r.trim()).filter(Boolean)
    : [
        // Core Private
        'Epistetechnician/abzu',
        'Epistetechnician/playbox-private',
        'Epistetechnician/strata-hub',
        'Epistetechnician/tessera',
        'Epistetechnician/veriloop',
        'Epistetechnician/formasec',
        'Epistetechnician/patelshaan-lab',
        // Core Public
        'Epistetechnician/playbox',
        'Epistetechnician/patelshaan',
        'Epistetechnician/hermes-agent',
        'Epistetechnician/hermes-playbox-plugin',
        'Epistetechnician/unkernel',
        'Epistetechnician/homebrew-playbox',
        'Epistetechnician/composed-zk-benchmark-os',
        'Epistetechnician/HyperIntel',
        'Epistetechnician/hyperAI',
      ],
};
