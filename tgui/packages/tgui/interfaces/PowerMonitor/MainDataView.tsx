import { useState } from 'react';
import { Chart, Flex, LabeledList, ProgressBar, Section, Tabs } from 'tgui-core/components';
import { toFixed } from 'tgui-core/math';

import { useBackend } from '../../backend';
import { ApcView } from './ApcView';
import { ConsoleSelectedViewData } from './DataStructures';
import { SharedGenericView } from './SharedGenericView';
import { SharedStorageView } from './SharedStorageView';

const PEAK_DRAW = 600000;

export const MainDataView = () => {
  const { data } = useBackend<ConsoleSelectedViewData>();
  const { history, display_data } = data;
  const { supply, load } = display_data;
  const supply_now = history.supply[history.supply.length - 1] || 0;
  const demand_now = history.demand[history.demand.length - 1] || 0;
  const historical_supply = history.supply.map((value, i) => [i, value]);
  const historical_demand = history.demand.map((value, i) => [i, value]);
  const maxValue = Math.max(PEAK_DRAW, ...history.supply, ...history.demand);

  const [selectedMainTab, setSelectedMainTab] = useState('load');
  const [selectedLoadSubTab, setSelectedLoadSubTab] = useState('apcs');
  const [selectedSupplySubTab, setSelectedSupplySubTab] = useState('gens');

  const loadTabs = (
    <Tabs>
      <Tabs.Tab icon="toggle-on" selected={selectedLoadSubTab === 'apcs'} onClick={() => setSelectedLoadSubTab('apcs')}>
        APCs
      </Tabs.Tab>
      <Tabs.Tab
        icon="car-battery"
        selected={selectedLoadSubTab === 'storage'}
        onClick={() => setSelectedLoadSubTab('storage')}
      >
        Storage
      </Tabs.Tab>
      <Tabs.Tab icon="bolt" selected={selectedLoadSubTab === 'other'} onClick={() => setSelectedLoadSubTab('other')}>
        Other
      </Tabs.Tab>
    </Tabs>
  );

  const supplyTabs = (
    <Tabs>
      <Tabs.Tab
        icon="radiation"
        selected={selectedSupplySubTab === 'gens'}
        onClick={() => setSelectedSupplySubTab('gens')}
      >
        Generation
      </Tabs.Tab>
      <Tabs.Tab
        icon="car-battery"
        selected={selectedSupplySubTab === 'storage'}
        onClick={() => setSelectedSupplySubTab('storage')}
      >
        Storage
      </Tabs.Tab>
      <Tabs.Tab
        icon="bolt"
        selected={selectedSupplySubTab === 'other'}
        onClick={() => setSelectedSupplySubTab('other')}
      >
        Other
      </Tabs.Tab>
    </Tabs>
  );

  const pickLoadTab = () => {
    switch (selectedLoadSubTab) {
      case 'apcs':
        return <ApcView />;
      case 'storage':
        return <SharedStorageView smes={load.storage} />;
      case 'other':
        return <SharedGenericView devices={load.other} />;
      default:
        return 'WE SHOULDNT BE HERE';
    }
  };

  const pickSupplyTab = () => {
    switch (selectedSupplySubTab) {
      case 'gens':
        return <SharedGenericView devices={supply.gens} />;
      case 'storage':
        return <SharedStorageView smes={supply.storage} />;
      case 'other':
        return <SharedGenericView devices={supply.other} />;
      default:
        return 'WE SHOULDNT BE HERE';
    }
  };

  return (
    <>
      <Flex spacing={1}>
        <Flex.Item width="200px">
          <Section>
            <LabeledList>
              <LabeledList.Item label="Supply">
                <ProgressBar value={supply_now} minValue={0} maxValue={maxValue} color="green">
                  {toFixed(supply_now / 1000) + ' kW'}
                </ProgressBar>
              </LabeledList.Item>
              <LabeledList.Item label="Draw">
                <ProgressBar value={demand_now} minValue={0} maxValue={maxValue} color="red">
                  {toFixed(demand_now / 1000) + ' kW'}
                </ProgressBar>
              </LabeledList.Item>
            </LabeledList>
          </Section>
        </Flex.Item>
        <Flex.Item grow={1}>
          <Section fill ml={1}>
            <Chart.Line
              fillPositionedParent
              data={historical_supply}
              rangeX={[0, historical_supply.length - 1]}
              rangeY={[0, maxValue]}
              strokeColor="rgba(32, 177, 66, 1)"
              fillColor="rgba(32, 177, 66, 0.25)"
            />
            <Chart.Line
              fillPositionedParent
              data={historical_demand}
              rangeX={[0, historical_demand.length - 1]}
              rangeY={[0, maxValue]}
              strokeColor="rgba(219, 40, 40, 1)"
              fillColor="rgba(219, 40, 40, 0.25)"
            />
          </Section>
        </Flex.Item>
      </Flex>
      <Tabs>
        <Tabs.Tab
          icon="plug-circle-minus"
          selected={selectedMainTab === 'load'}
          onClick={() => setSelectedMainTab('load')}
        >
          Power Consumers
        </Tabs.Tab>
        <Tabs.Tab
          icon="bolt-lightning"
          selected={selectedMainTab === 'supply'}
          onClick={() => setSelectedMainTab('supply')}
        >
          Power Suppliers
        </Tabs.Tab>
      </Tabs>
      {selectedMainTab === 'load' ? loadTabs : supplyTabs}
      {selectedMainTab === 'load' ? pickLoadTab() : pickSupplyTab()}
    </>
  );
};
