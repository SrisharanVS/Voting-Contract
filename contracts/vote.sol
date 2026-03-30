pragma solidity ^0.8.28;

contract Vote {
    enum VoteSide { NONE, YES, NO }

    mapping(uint256 => mapping(uint256 => VoteSide)) public votes;

    event VoteCast(
        uint256 indexed marketId,
        uint256 nullifierHash,
        VoteSide voteSide
    );

    error AlreadyVoted();
    error InvalidVoteSide();

    function vote(
        uint256 nullifierHash,
        VoteSide voteSide,
        uint256 marketId
    ) external {
        if (voteSide == VoteSide.NONE) revert InvalidVoteSide();

        if (votes[marketId][nullifierHash] != VoteSide.NONE) {
            revert AlreadyVoted();
        }

        votes[marketId][nullifierHash] = voteSide;

        emit VoteCast(marketId, nullifierHash, voteSide);
    }
}
