// hardhat.config.js
require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: "0.8.20",
  networks: {
    uomi_finney: {
      url: process.env.UOMI_FINNEY_RPC_URL,
      accounts: [process.env.PRIVATE_KEY],
      chainId: 4386,
    },
  },
};