# frozen_string_literal: true

require 'spec_helper'
require 'puppet/type/networkmanager_connection'

RSpec.describe 'the networkmanager_connection type' do
  let(:properties) do
    Puppet::Type.type(:networkmanager_connection).type_definition.attributes.reject do |name, options|
      name == :ensure || %i[parameter namevar read_only].include?(options[:behaviour])
    end
  end

  it 'loads' do
    expect(Puppet::Type.type(:networkmanager_connection)).not_to be_nil
  end

  it 'requires all properties except ensure to be optional' do
    non_optional = properties.reject do |_name, options|
      options[:type].start_with?('Optional[')
    end

    expect(non_optional.keys).to be_empty
  end

  it 'does not define defaults for optional properties' do
    with_defaults = properties.select do |_name, options|
      options[:type].start_with?('Optional[') && options.key?(:default)
    end

    expect(with_defaults.keys).to be_empty
  end

  # nmcli reports aliased types by their full setting names.
  {
    'ethernet' => '802-3-ethernet',
    '802-3-ethernet' => '802-3-ethernet',
    'wifi' => '802-11-wireless',
    '802-11-wireless' => '802-11-wireless',
    'bridge' => 'bridge',
  }.each do |type, nmcli_type|
    it "canonicalizes type #{type} to #{nmcli_type}" do
      resource = Puppet::Type.type(:networkmanager_connection).new(name: 'lab-lan', type: type)

      expect(resource.rsapi_canonicalized_target_state[:type]).to eq(nmcli_type)
    end
  end
end
