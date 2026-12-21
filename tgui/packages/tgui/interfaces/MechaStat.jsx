import { Box, Button, Collapsible, Dropdown, LabeledList, NoticeBox, NumberInput, ProgressBar, Section } from 'tgui-core/components';
import { toFixed } from 'tgui-core/math';

import { useBackend } from '../backend';
import { Window } from '../layouts';

export const MechaStat = (props, context) => {
  const { act, data } = useBackend();
  const {
    equip_info,
    ui_theme,
  } = data;
  return (
    <Window theme={ui_theme} width={400} height={560}>
      <Window.Content scrollable>
        <MechInfo />
        <Collapsible title="Equipment">
          <EquipInfo />
        </Collapsible>
        <Collapsible title="Airtank">
          <TankInfo />
        </Collapsible>
        <Collapsible title="Electronics">
          <ElecInfo />
        </Collapsible>
        <Collapsible title="Permissions">
          <PermInfo />
        </Collapsible>
        <Collapsible title="Logs">
          <LogView />
        </Collapsible>
      </Window.Content>
    </Window>
  );
};

const MechInfo = (props, context) => {
  const { act, data } = useBackend();
  const {
    primary_occupant,
    occupant_job,
    chassis_name,
    integrity,
    cell,
    dna,
  } = data;
  return (
    <Section>
      <LabeledList>
        <LabeledList.Item label="Pilot">
          {primary_occupant}, {occupant_job}
        </LabeledList.Item>
        <LabeledList.Item label="DNA Lock">
          <Button
            icon="dna"
            content={dna ? dna : "Sample"}
            onClick={() => act('b_dna')}
            tooltip={dna ? "Reset the DNA lock" : "Lock the exosuit to the pilot's DNA"}
          />
        </LabeledList.Item>
        <LabeledList.Divider />
        <LabeledList.Item label="Chassis Name">
          <Button
            icon="pen"
            content={chassis_name}
            onClick={() => act('rename')}
            tooltip="Rename the chassis"
          />
        </LabeledList.Item>
        <LabeledList.Item label="Integrity">
          <ProgressBar
            value={integrity / 100}
            ranges={{
              good: [0.6, Infinity],
              average: [0.3, 0.6],
              bad: [-Infinity, 0.3],
            }}
          >
            {integrity + '%'}
          </ProgressBar>
        </LabeledList.Item>
        <LabeledList.Item label="Charge">
          <ProgressBar
            value={cell / 100}
            ranges={{
              good: [0.6, Infinity],
              average: [0.3, 0.6],
              bad: [-Infinity, 0.3],
            }}
          >
            {cell + '%'}
          </ProgressBar>
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};

const EquipInfo = (props, context) => {
  const { act, data } = useBackend();
  const {
    equip_info,
  } = data;
  return (
    <Section>
      {(equip_info.length &&
        equip_info.map((equipment) => (
          <Collapsible title={equipment.name} key={equipment.pos}>
            <LabeledList>
              <LabeledList.Item label="State">
                {equipment.ready}
              </LabeledList.Item>
              <LabeledList.Item label="Energy Usage">
                {equipment.energy_drain ? equipment.energy_drain : equipment.projectile_energy_cost} kJ
              </LabeledList.Item>
              <LabeledList.Item label="Type">
                {equipment.type}
              </LabeledList.Item>
              <LabeledList.Item
                label="Additional Info"
                buttons={equipment.can_rearm ?
                  <Button
                    icon="rotate"
                    content="Rearm"
                    onClick={() => act('e_rearm', { position: equipment.pos })}
                  />
                  :
                  ""
                }
              >
                {equipment.extra_info}
              </LabeledList.Item>
              <LabeledList.Divider />
              <LabeledList.Item label="Detach">
                <Button
                  icon="arrows-down-to-line"
                  content="Detach Equipment"
                  onClick={() => act('e_detach', { position: equipment.pos })}
                  color="red"
                />
              </LabeledList.Item>
            </LabeledList>
          </Collapsible>
      ))) || <NoticeBox>No Equipment Detected</NoticeBox>}
    </Section>
  );
};

const TankInfo = (props, context) => {
  const { act, data } = useBackend();
  const {
    tank_mode,
    tank_pressure,
    tank_temperature,
    cabin_pressure,
    cabin_temperature,
    air_connector,
  } = data;
  return (
    <Section>
      <LabeledList>
        <LabeledList.Item label="Taking from">
          <Button
            icon="fan"
            selected={tank_mode}
            content={tank_mode ? "Internal Airtank" : "Environment"}
            onClick={() => act('b_tank')}
          />
        </LabeledList.Item>
        <LabeledList.Item label="Tank Pressure">
          {tank_pressure}
        </LabeledList.Item>
        <LabeledList.Item label="Tank Temperature">
          {tank_temperature}
        </LabeledList.Item>
        <LabeledList.Divider />
        <LabeledList.Item label="Cabin Pressure">
          {cabin_pressure}
        </LabeledList.Item>
        <LabeledList.Item label="Cabin Temperature">
          {cabin_temperature}
        </LabeledList.Item>
        <LabeledList.Divider />
        <LabeledList.Item label="Connector">
          <Button
            icon={air_connector ? "circle-up" : "circle-down"}
            selected={air_connector}
            content={air_connector ? 'Disconnect' : 'Connect'}
            onClick={() => act('b_connector')}
            tooltip={air_connector ?
              "Connect to an atmospherics connector below the exosuit" :
              "Disconnect from an atmospherics connector below the exosuit"
            }
            />
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};

const ElecInfo = (props, context) => {
  const { act, data } = useBackend();
  const {
    lights,
    radio_mic,
    radio_speak,
    radio_freq,
    radio_freq_min,
    radio_freq_max,
    radio_can_reset,
    radio_freqlock,
  } = data;
  return (
    <Section>
      <LabeledList>
        <LabeledList.Item label="Lights">
          <Button
            icon="lightbulb"
            selected={lights}
            content={lights ? "On" : "Off"}
            onClick={() => act('b_lights')}
          />
        </LabeledList.Item>
        <LabeledList.Divider />
        <LabeledList.Item label="Microphone">
          <Button
            icon={radio_mic ? 'microphone' : 'microphone-slash'}
            selected={radio_mic}
            content={radio_mic ? "Enabled" : "Disabled"}
            onClick={() => act('b_mic')}
          />
        </LabeledList.Item>
        <LabeledList.Item label="Speaker">
           <Button
            icon={radio_speak ? 'volume-high' : 'volume-xmark'}
            selected={radio_speak}
            content={radio_speak ? "Enabled" : "Disabled"}
            onClick={() => act('b_speak')}
          />
        </LabeledList.Item>
        <LabeledList.Item label="Frequency">
          {(radio_freqlock && (
            <Box inline color="light-gray">
              {toFixed(radio_freq / 10, 1) + ' kHz'}
            </Box>
          )) || (
            <>
              <NumberInput
                animated
                unit="kHz"
                step={0.2}
                stepPixelSize={10}
                minValue={radio_freq_min / 10}
                maxValue={radio_freq_max / 10}
                value={radio_freq / 10}
                format={(value) => toFixed(value, 1)}
                onChange={(value) =>
                  act('b_freq', {
                    adjust: value - radio_freq / 10,
                  })
                }
              />
              <Button
                icon="undo"
                content=""
                disabled={!radio_can_reset}
                tooltip="Reset"
                onClick={() =>
                  act('frequency', {
                    tune: 'reset',
                  })
                }
                />
            </>
          )}
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};

const PermInfo = (props, context) => {
  const { act, data } = useBackend();
  const {
    dna,
    id,
    maint,
    ui_theme,
    ui_theme_ic,
    ui_styles,
  } = data;
  return (
    <Section>
      <LabeledList>
        <LabeledList.Item label="ID Upload Panel">
          <Button
            icon="id-card"
            selected={id}
            content={id ? "Unlocked" : "Locked"}
            onClick={() => act('b_id')} />
        </LabeledList.Item>
        <LabeledList.Item label="Maintenance Panel">
          <Button
            icon="wrench"
            selected={maint}
            content={maint ? "Unlocked" : "Locked"}
            onClick={() => act('b_maint')} />
        </LabeledList.Item>
        <LabeledList.Divider />
        <LabeledList.Item label="Theme">
          <Dropdown
            options={ui_styles}
            selected={ui_theme_ic}
            width="150px"
            height="20px"
            ml="2px"
            mr="2px"
            nochevron
            onSelected={(val) => act('b_theme', { style: val })}
          />
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};

const LogView = (props, context) => {
  const { act, data } = useBackend();
  const {
    logs,
  } = data;
  return (
    <Section height={20} fill scrollable>
      <Button icon="circle-xmark" content="Clear Log" color="bad" />
      <Box>
        {(logs.length &&
          logs.map((log, i) => (
            <Box
              key={i}
              p={1}
              mb={0.5}
              style={{
                backgroundColor: 'rgba(255,255,255,0.03)',
                border: '1px solid rgba(255,255,255,0.08)',
              }}
            >
              <Box fontSize="0.9em" color='label'>{log.time}</Box>
              <Box color={log.crit ? 'bad' : ''} bold={log.crit ? 'true' : ''}>
                {log.msg}
              </Box>
            </Box>
        ))) || <NoticeBox>Log Empty</NoticeBox>}
      </Box>
    </Section>
  );
};
