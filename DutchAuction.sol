// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title DutchAuction
/// @notice Sells one item at a price that decreases linearly from startPrice to floorPrice.
/// @dev Self-contained, no imports. Custom errors keep revert data compact.
contract DutchAuction {
    /// @notice Immutable sale parameters.
    struct Config {
        uint256 startPrice;
        uint256 floorPrice;
        uint256 startTime;
        uint256 endTime;
    }

    /// @notice Seller receives proceeds after a successful sale.
    address public immutable seller;
    /// @notice Human-readable item label.
    string public item;
    /// @notice Price at startTime.
    uint256 public immutable startPrice;
    /// @notice Lowest price, reached at endTime.
    uint256 public immutable floorPrice;
    /// @notice Unix timestamp when pricing begins.
    uint256 public immutable startTime;
    /// @notice Unix timestamp when the floor price is reached.
    uint256 public immutable endTime;
    /// @notice Duration of the linear decrease.
    uint256 public immutable duration;
    /// @notice True after a successful purchase.
    bool public sold;
    /// @notice True after the seller cancels an unsold auction.
    bool public cancelled;
    /// @notice Buyer address after a sale.
    address public buyer;
    /// @notice Price paid by the buyer.
    uint256 public paidPrice;
    /// @notice Accrued seller proceeds.
    uint256 public proceeds;

    /// @notice Emitted when the item is sold.
    event ItemSold(address indexed buyer, uint256 price);
    /// @notice Emitted when the seller cancels the auction.
    event AuctionCancelled(address indexed seller);
    /// @notice Emitted when proceeds are withdrawn.
    event ProceedsWithdrawn(address indexed seller, uint256 amount);

    /// @notice Seller address is zero.
    error InvalidSeller();
    /// @notice Item label is empty.
    error EmptyItem();
    /// @notice startPrice must exceed floorPrice.
    error InvalidPriceRange();
    /// @notice Duration must be greater than zero.
    error ZeroDuration();
    /// @notice Purchase attempted before startTime.
    error AuctionNotStarted();
    /// @notice Purchase attempted after cancellation or sale.
    error AuctionUnavailable();
    /// @notice Payment does not equal the current price.
    error IncorrectPayment(uint256 sent, uint256 required);
    /// @notice Caller is not the seller.
    error NotSeller();
    /// @notice Cancellation attempted while the auction is active.
    error AuctionActive();
    /// @notice No proceeds available.
    error NothingToWithdraw();
    /// @notice Native transfer failed.
    error TransferFailed();

    /// @notice Validates parameters and stores the auction configuration.
    constructor(
        address seller_,
        string memory item_,
        uint256 startPrice_,
        uint256 floorPrice_,
        uint256 startTime_,
        uint256 duration_
    ) {
        if (seller_ == address(0)) revert InvalidSeller();
        if (bytes(item_).length == 0) revert EmptyItem();
        if (startPrice_ <= floorPrice_) revert InvalidPriceRange();
        if (duration_ == 0) revert ZeroDuration();

        seller = seller_;
        item = item_;
        startPrice = startPrice_;
        floorPrice = floorPrice_;
        startTime = startTime_;
        duration = duration_;
        endTime = startTime_ + duration_;
    }

    /// @notice Current price for one item.
    /// @return The linearly interpolated price, clamped to floorPrice after endTime.
    function price() public view returns (uint256) {
        if (sold) return paidPrice;
        return priceAt(block.timestamp);
    }

    /// @notice Price at a specific timestamp, useful for off-chain previews.
    /// @param timestamp Unix timestamp to evaluate.
    /// @return The price at timestamp, clamped to the configured bounds.
    function priceAt(uint256 timestamp) public view returns (uint256) {
        if (timestamp <= startTime) return startPrice;
        if (timestamp >= endTime) return floorPrice;
        uint256 elapsed = timestamp - startTime;
        uint256 discount = ((startPrice - floorPrice) * elapsed) / duration;
        return startPrice - discount;
    }

    /// @notice Batch helper for off-chain price charts.
    /// @param timestamps Timestamps to evaluate.
    /// @return prices Price for each timestamp.
    function batchPriceAt(uint256[] calldata timestamps) external view returns (uint256[] memory prices) {
        prices = new uint256[](timestamps.length);
        for (uint256 i = 0; i < timestamps.length; i++) {
            prices[i] = priceAt(timestamps[i]);
        }
    }

    /// @notice Buy the item at the current price.
    /// @dev Sends no change. The exact current price must be supplied.
    function buy() external payable {
        if (block.timestamp < startTime) revert AuctionNotStarted();
        if (sold || cancelled) revert AuctionUnavailable();
        uint256 required = priceAt(block.timestamp);
        if (msg.value != required) revert IncorrectPayment(msg.value, required);

        sold = true;
        buyer = msg.sender;
        paidPrice = required;
        proceeds += required;
        emit ItemSold(msg.sender, required);
    }

    /// @notice Cancel an unsold auction before it starts or after it ends.
    /// @dev Prevents cancellation during the active sale window.
    function cancel() external {
        if (msg.sender != seller) revert NotSeller();
        if (sold) revert AuctionUnavailable();
        if (cancelled) revert AuctionUnavailable();
        if (block.timestamp >= startTime && block.timestamp < endTime) revert AuctionActive();

        cancelled = true;
        emit AuctionCancelled(msg.sender);
    }

    /// @notice Withdraw accrued proceeds to the seller.
    function withdrawProceeds() external {
        if (msg.sender != seller) revert NotSeller();
        uint256 amount = proceeds;
        if (amount == 0) revert NothingToWithdraw();
        proceeds = 0;
        (bool ok, ) = payable(seller).call{value: amount}('');
        if (!ok) revert TransferFailed();
        emit ProceedsWithdrawn(seller, amount);
    }

    /// @notice Snapshot of the auction state for dashboards.
    /// @return config The immutable pricing configuration.
    /// @return isSold Whether the item has been sold.
    /// @return isCancelled Whether the seller cancelled.
    /// @return currentBuyer Buyer address, zero before sale.
    /// @return currentPrice Current price quote.
    function auctionInfo()
        external
        view
        returns (
            Config memory config,
            bool isSold,
            bool isCancelled,
            address currentBuyer,
            uint256 currentPrice
        )
    {
        config = Config(startPrice, floorPrice, startTime, endTime);
        isSold = sold;
        isCancelled = cancelled;
        currentBuyer = buyer;
        currentPrice = price();
    }
}
