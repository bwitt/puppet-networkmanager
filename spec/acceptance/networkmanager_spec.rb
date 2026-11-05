# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'networkmanager class' do
  let(:manifest) do
    <<~PUPPET
      class { 'networkmanager':
        manage_nm_package => true,
        manage_nm_service => true,
        service_ensure    => 'running',
        service_enable    => true,
      }
    PUPPET
  end

  it 'applies idempotently' do
    apply_manifest(manifest, catch_failures: true)
    apply_manifest(manifest, catch_changes: true)
  end

  describe package((fact('os.family') == 'Debian') ? 'network-manager' : 'NetworkManager') do
    it { is_expected.to be_installed }
  end

  describe service('NetworkManager') do
    it { is_expected.to be_running }
    it { is_expected.to be_enabled }
  end

  context 'with wait-online service management enabled' do
    # Starting wait-online blocks until the host is online, which depends on the
    # test environment. Stopping the oneshot unit does not affect networking.
    let(:manifest) do
      <<~PUPPET
        class { 'networkmanager':
          manage_nm_service_wait_online => true,
          service_wait_online_ensure    => 'stopped',
        }
      PUPPET
    end

    it 'applies idempotently' do
      apply_manifest(manifest, catch_failures: true)
      apply_manifest(manifest, catch_changes: true)
    end

    describe service('NetworkManager-wait-online') do
      it { is_expected.not_to be_running }
      it { is_expected.to be_enabled }
    end
  end
end
