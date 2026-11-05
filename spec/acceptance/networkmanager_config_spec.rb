# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'networkmanager configuration' do
  # add a drop-in and dont manage the service so will not be restarted
  let(:config_file) { '/etc/NetworkManager/conf.d/99-puppet-acceptance.conf' }
  let(:manifest) do
    <<~PUPPET
      class { 'networkmanager':
        manage_nm_service => false,
        manage_nm_config  => true,
        config_file       => '#{config_file}',
        config_file_mode  => '0640',
        options           => {
          'logging' => {
            'level' => 'INFO',
          },
        },
      }
    PUPPET
  end

  after do
    shell("rm -f '#{config_file}'")
  end

  it 'manages a drop-in that NetworkManager loads' do
    apply_manifest(manifest, catch_failures: true)
    apply_manifest(manifest, catch_changes: true)

    expect(file(config_file)).to be_file
    expect(file(config_file)).to be_mode 640
    expect(file(config_file)).to be_owned_by 'root'
    expect(file(config_file)).to be_grouped_into 'root'
    expect(file(config_file).content).to match(%r{^\[logging\]\nlevel=INFO$})

    config = shell('NetworkManager --print-config').stdout
    expect(config).to include(File.basename(config_file))
    expect(config).to match(%r{^level=INFO$})
  end
end
