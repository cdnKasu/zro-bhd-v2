import React from 'react';
import { Inventory } from '../../typings';
import WeightBar from '../utils/WeightBar';
import InventorySlot from './InventorySlot';
import InventoryContext from './InventoryContext';
import { getTotalWeight } from '../../helpers';
import { createPortal } from 'react-dom';

const InventoryGrid: React.FC<{ inventory: Inventory }> = ({ inventory }) => {
  const weight = React.useMemo(
    () => (inventory.maxWeight !== undefined ? Math.floor(getTotalWeight(inventory.items)*1000)/1000 : 0),
    [inventory.maxWeight, inventory.items]
  );

  return (
    <>
      <div className="inventory-panel-wrapper">
      <div className="inventory-grid-wrapper">
        <div>
          <div className="inventory-grid-header-wrapper">
            <span className="inventory-name">{inventory.label}</span>
          </div>
        </div>
        <div className="inventory-grid-container">
          <>
            {inventory.items.map((item) => (  
              <InventorySlot key={`${inventory.type}-${inventory.id}-${item.slot}`} item={item} inventory={inventory} />
            ))}
            {inventory.type === 'player' && createPortal(<InventoryContext />, document.body)}
          </>
        </div>
        <div>
        <WeightBar percent={inventory.maxWeight ? (weight / inventory.maxWeight) * 100 : 0} />
          <div className="inventory-grid-header-wrapper">
            {/* {inventory.maxWeight && (
              <p>
                <span>{weight / 1000}</span>/{inventory.maxWeight / 1000}lbs
              </p>
            )} */}
          </div>

        </div>
      </div>
      <div className='inventory-footer-weight'>
        {inventory.maxWeight && (
            <p>
              <span>{weight / 1000}</span>/{inventory.maxWeight / 1000}lbs
            </p>
          )}
      </div>

      </div>

    </>
  );
};

export default InventoryGrid;
